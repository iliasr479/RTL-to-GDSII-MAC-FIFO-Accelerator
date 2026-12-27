# save_image.tcl - render an .odb to PNG
# run with: QT_QPA_PLATFORM=offscreen openroad -gui -no_splash save_image.tcl
read_db $::env(ODB)
catch {gui::fit}
if {[catch {save_image -width 2400 $::env(PNG)} err]} { puts "SAVE_IMAGE_ERROR: $err" }
exit
