# Definitional proc to organize widgets for parameters.
proc init_gui { IPINST } {
  ipgui::add_param $IPINST -name "Component_Name"
  ipgui::add_param $IPINST -name "OUT_TYPE" -widget comboBox

}

proc update_PARAM_VALUE.GEN_V6_STRETCH { PARAM_VALUE.GEN_V6_STRETCH } {
	# Procedure called to update GEN_V6_STRETCH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.GEN_V6_STRETCH { PARAM_VALUE.GEN_V6_STRETCH } {
	# Procedure called to validate GEN_V6_STRETCH
	return true
}

proc update_PARAM_VALUE.MIXMUX16_MASK_SRC { PARAM_VALUE.MIXMUX16_MASK_SRC } {
	# Procedure called to update MIXMUX16_MASK_SRC when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.MIXMUX16_MASK_SRC { PARAM_VALUE.MIXMUX16_MASK_SRC } {
	# Procedure called to validate MIXMUX16_MASK_SRC
	return true
}

proc update_PARAM_VALUE.OUT_TYPE { PARAM_VALUE.OUT_TYPE } {
	# Procedure called to update OUT_TYPE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.OUT_TYPE { PARAM_VALUE.OUT_TYPE } {
	# Procedure called to validate OUT_TYPE
	return true
}


proc update_MODELPARAM_VALUE.OUT_TYPE { MODELPARAM_VALUE.OUT_TYPE PARAM_VALUE.OUT_TYPE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.OUT_TYPE}] ${MODELPARAM_VALUE.OUT_TYPE}
}

proc update_MODELPARAM_VALUE.MIXMUX16_MASK_SRC { MODELPARAM_VALUE.MIXMUX16_MASK_SRC PARAM_VALUE.MIXMUX16_MASK_SRC } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.MIXMUX16_MASK_SRC}] ${MODELPARAM_VALUE.MIXMUX16_MASK_SRC}
}

proc update_MODELPARAM_VALUE.GEN_V6_STRETCH { MODELPARAM_VALUE.GEN_V6_STRETCH PARAM_VALUE.GEN_V6_STRETCH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.GEN_V6_STRETCH}] ${MODELPARAM_VALUE.GEN_V6_STRETCH}
}

