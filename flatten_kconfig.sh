#SPDX-License-Identifier: GPL-2.0-only
#Copyright (c) 2024 Qualcomm Innovation Center, Inc. All rights reserved.

#!/usr/bin/env bash

set -e

while IFS= read -r line ; do
	if [[ "$line" =~ source\ \"(.*)\" ]] ; then
		f="${BASH_REMATCH[1]/(/{}"
		f="${f/)/\}}"
		# Moto links the modules repo at motorola/kernel/modules; here it lives at
		# vendor/motorola/sm8845-modules/motorola.
		f="${f/#motorola\/kernel\/modules\//vendor\/motorola\/sm8845-modules\/motorola\/}"
		# shellcheck disable=SC2086
		"$0" "$(eval echo "${f}")"
	else
		printf "%s\n" "$line"
	fi
done < $1
