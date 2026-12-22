#!/usr/bin/env bash

set -e

#
# Nerves common post-build hook
#

NERVES_SYSTEM_BR_VERSION=$(cat "$BR2_EXTERNAL_NERVES_PATH/VERSION")
NERVES_SYSTEM_VERSION=$(cat "$NERVES_DEFCONFIG_DIR/VERSION")
NERVES_SYSTEM_NAME=$(basename "$NERVES_DEFCONFIG_DIR")

# The kernel's release string is only known once it's built. It's informational,
# so leave it out rather than fail the build if it's missing.
NERVES_LINUX_VERSION=""
if [[ -f "$NERVES_LINUX_DIR/include/config/kernel.release" ]]; then
    NERVES_LINUX_VERSION=$(cat "$NERVES_LINUX_DIR/include/config/kernel.release")
fi

# Approximate an os-release
cat << EOF > "$TARGET_DIR/usr/lib/os-release"
NAME=Nerves
ID=nerves
NERVES_SYSTEM_BR_VERSION=$NERVES_SYSTEM_BR_VERSION
NERVES_SYSTEM_NAME=$NERVES_SYSTEM_NAME
NERVES_SYSTEM_VERSION=$NERVES_SYSTEM_VERSION
NERVES_BUILDROOT_VERSION=$BR2_VERSION
NERVES_OTP_VERSION=$NERVES_OTP_VERSION
NERVES_ERTS_VERSION=$NERVES_ERTS_VERSION
NERVES_LINUX_VERSION=$NERVES_LINUX_VERSION
EOF

# Publish the same versions for tools off the device. Releases attach this file
# and other projects depend on its fields, so only add fields here and bump
# schema_version for anything else.
cat << EOF > "$BASE_DIR/build-info.json"
{
  "schema_version": 1,
  "name": "$NERVES_SYSTEM_NAME",
  "version": "$NERVES_SYSTEM_VERSION",
  "nerves_system_br": "$NERVES_SYSTEM_BR_VERSION",
  "buildroot": "$BR2_VERSION",
  "otp": "$NERVES_OTP_VERSION",
  "erts": "$NERVES_ERTS_VERSION",
  "linux": "$NERVES_LINUX_VERSION"
}
EOF

"$BR2_EXTERNAL_NERVES_PATH/scripts/scrub-target.sh" "$1"
