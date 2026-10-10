# SVA Agent - VC Formal TCL安全入口模板
# 此文件只使用Tcl内建命令，不调用任何未核实的VC Formal命令。

set app_name "UNCONFIGURED"
set tool_version "UNVERIFIED"

puts "SVA Agent safe TCL entry"
puts "App: $app_name"
puts "Tool version: $tool_version"
puts "请先核实本机版本，并在对应app的专用模板中填入经帮助确认的命令。"
error "No verified VC Formal command sequence configured."
