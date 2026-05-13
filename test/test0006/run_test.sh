#! /bin/sh
## Copyright (C) 2026 M2-Mesoplanet contributors
## This file is part of M2-Mesoplanet.
##
## M2-Mesoplanet is free software: you can redistribute it and/or modify
## it under the terms of the GNU General Public License as published by
## the Free Software Foundation, either version 3 of the License, or
## (at your option) any later version.

set -x

TMPDIR="test/test0006/tmp"

rm -rf ${TMPDIR}
mkdir -p ${TMPDIR}

printf '#define EMPTY ' > ${TMPDIR}/define_eof.c
bin/M2-Mesoplanet \
	-E \
	-f ${TMPDIR}/define_eof.c \
	-o ${TMPDIR}/define_eof.out \
	|| exit 1

mkdir -p ${TMPDIR}/missing
printf '#include "missing.h"\n' > ${TMPDIR}/missing/missing_include.c
(
	cd ${TMPDIR}/missing || exit 1
	../../../../bin/M2-Mesoplanet \
		-E \
		-f missing_include.c \
		-o missing_include.out \
		>missing_include.stdout \
		2>missing_include.stderr
	status=$?
	if [ ${status} -eq 0 ]; then
		exit 2
	fi
	if [ ${status} -eq 139 ]; then
		exit 3
	fi
	grep -q "unable to read file" missing_include.stderr || exit 4
	exit 0
) || exit 5

LONG_TMPDIR="${TMPDIR}/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
mkdir -p ${LONG_TMPDIR}
bin/M2-Mesoplanet \
	--temp-directory ${LONG_TMPDIR} \
	-c \
	-f test/test0000/return.c \
	-o ${LONG_TMPDIR}/return.o \
	|| exit 6

test -f ${LONG_TMPDIR}/return.o || exit 7
exit 0
