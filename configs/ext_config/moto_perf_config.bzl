# Generated from configs/ext_config/moto-canoe-perf.config, which only contains
# comments. The device DTB selection below comes from
# configs/ext_config/moto-canoe-vantage.config: VANTAGE_DTB depends on
# MMI_DEVICE_DTBS, so both are needed for CONFIG_VANTAGE_DTB to stay enabled.
#
# The remaining entries of moto-canoe-vantage.config are not carried over: that
# fragment also lists camera/capsense/charger features whose Kconfig symbols
# (CAPSENSE_USB_CAL, CAPSENSE_HALL_CAL, USE_POWER_SUPPLY_ONLINE,
# MMI_PHONE_CASE_SUPPORT, MSC_BQ_PIN_SHORT_PANIC, WONDER_SUPPORT,
# WLC_OVERHEAT_PROTECT) do not exist in this tree.
moto_perf_config = {
    "CONFIG_MMI_DEVICE_DTBS": "y",
    "CONFIG_VANTAGE_DTB": "y",
}
