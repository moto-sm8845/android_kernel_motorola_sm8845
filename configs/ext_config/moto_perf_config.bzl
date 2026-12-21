# Hand-maintained, not generated: nothing in this tree turns the .config
# fragments in this directory into .bzl modules, and the modules are what
# kleaf-scripts/targets/canoe.bzl actually loads. After merging Motorola
# configs, check this file against its fragments with
#
#     configs/ext_config/check_ext_config.py
#
# The DTB entries below are the ones moto-canoe-vantage.config and
# moto-canoe-avr.config set that have a Kconfig entry here
# (moto-canoe-perf.config is comment-only). Both DTB symbols depend on
# MMI_DEVICE_DTBS, so all three are needed for CONFIG_VANTAGE_DTB and
# CONFIG_AVR_DTB to stay enabled. One canoe_perf build serves every sm8845
# product, so this module is a union and not a per-device choice; both symbols
# have to be set for either device to build at all:
#
#  - sm8845-devicetrees/qcom/Makefile adds alor-vantage-base.dtb and the
#    alor-vantage-*-overlay.dtbo files for CONFIG_VANTAGE_DTB, and
#    alor-avr-base.dtb plus alor-avr-evb-overlay.dtbo for CONFIG_AVR_DTB, so
#    the one build carries both products' trees. Which of them a device boots
#    is not a kernel decision: avr and vantage each narrow the dtb and dtbo
#    images they pack with TARGET_MERGE_DTBS_WILDCARD /
#    TARGET_MERGE_DTBOS_WILDCARD, and the bootloader matches what it is given
#    by platform id.
#
#  - Both symbols also guard the same single-MPSS-region assignment in
#    drivers/remoteproc/qcom_q6v5_pas.c, so dropping either one would give the
#    other device's modem two MPSS regions.
#
# The MOTO_* entries are for moto_sched, a DDK module rather than kernel code.
# moto_sched.bzl selects locking/mutex.c, locking/rwsem.c, locking/futex.c and
# the MDPF sources with conditional_srcs on CONFIG_MOTO_MUTEX_INHERIT,
# CONFIG_MOTO_RWSEM_INHERIT, CONFIG_MOTO_FUTEX_INHERIT and
# CONFIG_MOTO_ENABLE_MDPF, and msched_common.c gates the MDPF sysfs/uclamp code
# on the last one at compile time, so all four have to be in the kernel config
# for the module to be built with those sources. The symbols are declared in
# sm8845-modules/motorola/drivers/moto_sched/Kconfig, which Kconfig.msm sources
# and :kconfig.msm.generated flattens into Kconfig.ext for the kernel build, so
# the config merge keeps them instead of dropping them as unknown.
# moto-canoe.config sets MUTEX, RWSEM and MDPF (moto_consolidate_config.bzl
# carries the same three for the consolidate variant), but nothing enables the
# futex owner boost: moto_sched/Android.mk has its MOTO_FUTEX_INHERIT assignment
# commented out, so it is enabled here deliberately, for both products.
# MOTO_LOCKING_2 stays with the consolidate variant. moto_sched.bzl selects no
# source on it, but the module's own code branches on it: msched_main.c calls
# msched_oemdata_init() instead of the oem-data size test, msched_common.c
# leaves android_vh_dup_task_struct to the v2 path, and locking_main.h drops the
# UX_ENABLE_LOCK gate. Enabling it here would change what the perf build
# compiles, which is a separate decision from the four symbols above.
# SCHED_MOTO_UNFAIR is set because it guards struct msched_ops and the
# set_moto_sched_enabled()/set_moto_sched_ops() exports in walt.h and walt.c;
# without it moto_sched cannot compile or link. moto-canoe.config sets it to m.
#
# The rest of moto-canoe-vantage.config is not carried over: that fragment also
# lists camera/capsense/charger features whose Kconfig symbols
# (CAPSENSE_USB_CAL, CAPSENSE_HALL_CAL, USE_POWER_SUPPLY_ONLINE,
# MMI_PHONE_CASE_SUPPORT, MSC_BQ_PIN_SHORT_PANIC, WONDER_SUPPORT,
# WLC_OVERHEAT_PROTECT) do not exist in this tree, so they are skipped by the
# checker and would be dropped by the config merge anyway.
# Both the avr and vantage stock fragments set QTI_PAGE_COMPRESSION_ENGINE to
# n, but canoe_perf_config.bzl enables it as m, so override it here.
#
# The camera, sensor and scheduler features below are the stock symbols that
# this tree *does* declare, which the build was silently missing. Every one is
# a bool with no `depends on`, gating an #ifdef in a shared driver, so enabling
# it compiles a code path that activates on hardware presence and is inert on a
# product without that hardware. The ones marked "both" are set by the avr and
# vantage fragments alike; the rest are vantage's alone, and avr runs them
# harmlessly for the same reason. MOT_STABILITY_FIXES is not cosmetic: it is
# Motorola's static-analysis fix set (null derefs, out-of-bounds).
# MOT_DRV_OIS_AF_USE_SAME_IC and MOT_SENSOR_PRE_POWERUP are written down as n
# even though n is already the Kconfig default, so this module stays a faithful
# mirror of the fragments and check_ext_config.py has nothing to report.
moto_perf_config = {
    "CONFIG_MMI_DEVICE_DTBS": "y",
    "CONFIG_VANTAGE_DTB": "y",
    "CONFIG_AVR_DTB": "y",
    "CONFIG_QTI_PAGE_COMPRESSION_ENGINE": "n",
    # Stock camera, sensor and scheduler features.
    "CONFIG_CCI_DEBUG_INTF": "y",  # both
    "CONFIG_CAM_SENSOR_PROBE_DEBUG": "y",  # both
    "CONFIG_MOT_PON_LOG": "y",  # both
    "CONFIG_RICHTAP_FOR_PMIC_ENABLE": "y",  # both
    "CONFIG_SCHED_WALT_MIDPOINT": "m",  # both
    "CONFIG_CAM_SENSOR_CTLE_FOR_URUS": "y",
    "CONFIG_DMABUF_LLM_HEAPS": "y",
    "CONFIG_MOT_ATT_PD_WORKAROUND": "y",
    "CONFIG_MOT_DRV_AF_NOISE_ELIMINATION": "y",
    "CONFIG_MOT_DRV_OIS_AFTER_SALES_SERVICE": "y",
    "CONFIG_MOT_DRV_OIS_AF_DRIFT": "y",
    "CONFIG_MOT_DRV_OIS_AF_USE_SAME_IC": "n",
    "CONFIG_MOT_DRV_OIS_DEINIT": "y",
    "CONFIG_MOT_DRV_OIS_DRIVER": "y",
    "CONFIG_MOT_DRV_OIS_DW9784_DRIVER": "y",
    "CONFIG_MOT_DRV_OIS_EARLY_UPGRADE_FW": "y",
    "CONFIG_MOT_DRV_OIS_MODIFY_VDDIO": "y",
    "CONFIG_MOT_DRV_OIS_SEM1218S_DRIVER": "y",
    "CONFIG_MOT_DRV_PROBE_SUB_DEVICE": "y",
    "CONFIG_MOT_DRV_SHAKE_LENS_PROTECTION": "y",
    "CONFIG_MOT_SENSOR_PRE_POWERUP": "n",
    "CONFIG_MOT_STABILITY_FIXES": "y",
    # moto_sched locking.
    "CONFIG_MOTO_MUTEX_INHERIT": "y",
    "CONFIG_MOTO_RWSEM_INHERIT": "y",
    "CONFIG_MOTO_FUTEX_INHERIT": "y",
    "CONFIG_MOTO_ENABLE_MDPF": "y",
    "CONFIG_SCHED_MOTO_UNFAIR": "m",
}
