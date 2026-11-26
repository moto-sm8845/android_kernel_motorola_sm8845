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
# moto_sched.bzl selects locking/mutex.c, locking/rwsem.c and the MDPF sources
# with conditional_srcs on CONFIG_MOTO_MUTEX_INHERIT, CONFIG_MOTO_RWSEM_INHERIT
# and CONFIG_MOTO_ENABLE_MDPF, and msched_common.c gates the MDPF sysfs/uclamp
# code on the last one at compile time. CONFIG_MOTO_FUTEX_INHERIT is omitted
# because the futex owner-boost code is not ported safely to 6.12 (ABI/UAF bug)
# and stock leaves it disabled as well.
# MOTO_LOCKING_2 stays with the consolidate variant.
# SCHED_MOTO_UNFAIR is set because it guards struct msched_ops and the
# set_moto_sched_enabled()/set_moto_sched_ops() exports in walt.h and walt.c;
# without it moto_sched cannot compile or link. moto-canoe.config sets it to m.
#
# Both the avr and vantage stock fragments set QTI_PAGE_COMPRESSION_ENGINE to
# n, but canoe_perf_config.bzl enables it as m, so override it here.
#
# Symbols shared by both avr and vantage live in moto_perf_config. Symbols
# specific to vantage (including camera ABI/register overrides, DMABUF_LLM_HEAPS,
# hall/phone-case/wireless-charger/wonder features) live in
# moto_perf_vantage_config and are applied only when
# --//vendor/motorola/sm8845:moto_product=vantage is selected.
moto_perf_config = {
    "CONFIG_MMI_DEVICE_DTBS": "y",
    "CONFIG_VANTAGE_DTB": "y",
    "CONFIG_AVR_DTB": "y",
    "CONFIG_QTI_PAGE_COMPRESSION_ENGINE": "n",
    # Stock camera, sensor, capsense, charger and scheduler features shared by
    # both avr and vantage.
    "CONFIG_CAM_SENSOR_PROBE_DEBUG": "y",
    "CONFIG_CAPSENSE_USB_CAL": "y",
    "CONFIG_CCI_DEBUG_INTF": "y",
    "CONFIG_MOT_PON_LOG": "y",
    "CONFIG_RICHTAP_FOR_PMIC_ENABLE": "y",
    "CONFIG_SCHED_WALT_MIDPOINT": "m",
    "CONFIG_USE_POWER_SUPPLY_ONLINE": "y",
    # moto_sched locking.
    "CONFIG_MOTO_MUTEX_INHERIT": "y",
    "CONFIG_MOTO_RWSEM_INHERIT": "y",
    "CONFIG_MOTO_ENABLE_MDPF": "y",
    "CONFIG_MOTO_SWAP_KERNEL_FLAG": "y",
    "CONFIG_SCHED_MOTO_UNFAIR": "m",
}

# Vantage-only config overrides applied via :moto_product_vantage so avr does
# not inherit vantage camera ABI/register flags or vantage-only hardware
# features.
moto_perf_vantage_config = {
    "CONFIG_CAM_SENSOR_CTLE_FOR_URUS": "y",
    "CONFIG_CAPSENSE_HALL_CAL": "y",
    "CONFIG_DMABUF_LLM_HEAPS": "y",
    "CONFIG_MMI_PHONE_CASE_SUPPORT": "y",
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
    "CONFIG_WLC_OVERHEAT_PROTECT": "y",
    # CONFIG_MSC_BQ_PIN_SHORT_PANIC omitted: the stock vantage fragment enables
    # it, but it turns a BQ pin-short report into BUG_ON() in
    # charge_pump_glink.c and panics the device; leave it off until the charger
    # path is verified on hardware.
    # CONFIG_WONDER_SUPPORT omitted: qcacld-3.0 (WLAN.LA.2.0.r3-10800) expects
    # WonderTap 1.7+ struct wondertap_station_info, while motorola/drivers/wonder
    # in this tree implements WONDER_VERSION_1_6_3.
}

