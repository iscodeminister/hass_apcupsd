#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly ROOT_DIR
readonly GENERATOR="${ROOT_DIR}/apcupsd/rootfs/usr/bin/apcupsd-config"
TEST_DIR="$(mktemp -d)"
readonly TEST_DIR

cleanup() {
    rm -rf "${TEST_DIR}"
}
trap cleanup EXIT

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

assert_contains() {
    local file="$1"
    local expected="$2"

    grep -Fqx "${expected}" "${file}" || fail "Expected '${expected}' in ${file}"
}

assert_not_contains() {
    local file="$1"
    local unexpected="$2"

    if grep -Fqx "${unexpected}" "${file}"; then
        fail "Did not expect '${unexpected}' in ${file}"
    fi
}

make_mock_bashio() {
    local mock_file="$1"

    cat > "${mock_file}" <<'EOF'
bashio::config() {
    case "$1" in
        connection_mode) printf '%s\n' "${TEST_CONNECTION_MODE:-usb}" ;;
        network_host) printf '%s\n' "${TEST_NETWORK_HOST:-}" ;;
        network_port) printf '%s\n' "${TEST_NETWORK_PORT:-3551}" ;;
        ups_name) printf '%s\n' "${TEST_UPS_NAME:-UPS}" ;;
        poll_interval) printf '%s\n' "${TEST_POLL_INTERVAL:-10}" ;;
        *) return 1 ;;
    esac
}

bashio::var.has_value() {
    [[ -n "${1:-}" ]]
}

bashio::exit.nok() {
    printf '%s\n' "$1" >&2
    exit 1
}

bashio::log.info() {
    :
}
EOF
}

run_generator() {
    local name="$1"
    local output="${TEST_DIR}/${name}.conf"
    local mock_file="${TEST_DIR}/${name}-bashio"

    make_mock_bashio "${mock_file}"
    BASH_ENV="${mock_file}" APCUPSD_CONFIG_PATH="${output}" bash "${GENERATOR}"
    printf '%s\n' "${output}"
}

usb_config="$({
    TEST_CONNECTION_MODE=usb \
        TEST_UPS_NAME=Office_UPS \
        run_generator usb
})"
assert_contains "${usb_config}" "UPSNAME Office_UPS"
assert_contains "${usb_config}" "UPSCABLE usb"
assert_contains "${usb_config}" "UPSTYPE usb"
assert_contains "${usb_config}" "DEVICE "
assert_not_contains "${usb_config}" "POLLTIME 10"
assert_contains "${usb_config}" "NETSERVER on"
assert_contains "${usb_config}" "NISIP 0.0.0.0"
assert_contains "${usb_config}" "NISPORT 3551"
assert_contains "${usb_config}" "BATTERYLEVEL 0"
assert_contains "${usb_config}" "MINUTES 0"
assert_contains "${usb_config}" "KILLDELAY 0"

network_config="$({
    TEST_CONNECTION_MODE=network \
        TEST_NETWORK_HOST=ups-server.local \
        TEST_NETWORK_PORT=4551 \
        TEST_UPS_NAME=Remote-UPS \
        TEST_POLL_INTERVAL=15 \
        run_generator network
})"
assert_contains "${network_config}" "UPSNAME Remote-UPS"
assert_contains "${network_config}" "UPSCABLE ether"
assert_contains "${network_config}" "UPSTYPE net"
assert_contains "${network_config}" "DEVICE ups-server.local:4551"
assert_contains "${network_config}" "POLLTIME 15"

assert_generator_fails() {
    local name="$1"
    local host="$2"
    local expected="$3"
    local mock_file="${TEST_DIR}/${name}-bashio"

    make_mock_bashio "${mock_file}"
    if TEST_CONNECTION_MODE=network \
        TEST_NETWORK_HOST="${host}" \
        BASH_ENV="${mock_file}" \
        APCUPSD_CONFIG_PATH="${TEST_DIR}/${name}.conf" \
        bash "${GENERATOR}" 2> "${TEST_DIR}/${name}.err"; then
        fail "Expected network host '${host}' to fail"
    fi
    assert_contains "${TEST_DIR}/${name}.err" "${expected}"
}

assert_generator_fails \
    missing-host \
    '' \
    'The network_host option is required in network mode'
assert_generator_fails \
    whitespace-host \
    'bad host' \
    'The network_host option must be a hostname or IPv4 address without a port'
assert_generator_fails \
    embedded-port \
    'ups.example:4551' \
    'The network_host option must be a hostname or IPv4 address without a port'
assert_generator_fails \
    ipv6-host \
    '2001:db8::10' \
    'The network_host option must be a hostname or IPv4 address without a port'
assert_generator_fails \
    comment-host \
    'ups#server' \
    'The network_host option must be a hostname or IPv4 address without a port'

printf 'All APCUPSD configuration tests passed.\n'
