TERMUX_PKG_HOMEPAGE=https://ultraxas.com
TERMUX_PKG_DESCRIPTION="Xro 8.6 autonomous AI coding agent CLI by ULTRAXAS"
TERMUX_PKG_LICENSE="Apache-2.0"
TERMUX_PKG_MAINTAINER="ULTRAXAS <contact@ultraxas.com>"
TERMUX_PKG_VERSION="3.0.3"
TERMUX_PKG_SRCURL="https://ultraxas.com/termux/xro_${TERMUX_PKG_VERSION}_all.deb"
TERMUX_PKG_SHA256=REPLACE_WITH_SHA256_OF_PUBLISHED_xro_3.0.3_all.deb
TERMUX_PKG_DEPENDS="bun, opentui"
TERMUX_PKG_BUILD_IN_SRC=true
TERMUX_PKG_PLATFORM_INDEPENDENT=true

termux_step_make_install() {
	# The upstream source is itself a prebuilt .deb produced by
	# apps/cli/script/build-termux.ts (which already bundles a bun-patched
	# @opentui/core with an android branch in its native resolver, and a
	# launcher that sets LANG/LC_ALL when no UTF-8 locale is present). Just
	# re-extract its payload into place; nothing left to patch here.
	ar x "${TERMUX_PKG_BUILDDIR}/xro_${TERMUX_PKG_VERSION}_all.deb" data.tar.xz
	tar -xf data.tar.xz -C "${TERMUX_PREFIX}/../"
}
