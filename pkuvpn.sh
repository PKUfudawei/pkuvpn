#!/bin/sh

if ! command -v openconnect >/dev/null 2>&1; then
    printf '%s\n' '未找到 openconnect，请先安装。 / openconnect is required; please install it first.' >&2
    exit 127
fi

exec sudo openconnect --protocol=pulse "$@" https://vpn.pku.edu.cn
