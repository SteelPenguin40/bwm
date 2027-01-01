# bwm: check, test, build and install. The binary lands in ~/.config/bwm/bwm.
# Copyright (C) 2026 Patrick Risher
# SPDX-License-Identifier: GPL-3.0-or-later

.PHONY: all install test

all:
	./apply

install:
	./apply

test:
	PATH="$(HOME)/.local/share/blood/bin:$(HOME)/.blood/bin:$$PATH" blood test .