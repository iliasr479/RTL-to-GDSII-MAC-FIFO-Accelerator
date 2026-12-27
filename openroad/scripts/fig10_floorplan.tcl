# fig10_floorplan.tcl - paper-style floorplan: pad ring only, PDN/rows/tracks hidden
read_db $::env(ODB)
foreach c {"Nets/Power" "Nets/Ground" "Nets/Signal" "Nets/Clock" "Misc/Rows" "Rows" "Tracks" "Tracks/Pref" "Tracks/Non Pref" "Misc/Tracks" "Shape Types/Routing" "Shape Types/Special Nets" "Misc/Blockages" "Blockages"} {
  if {[catch {gui::set_display_controls $c visible false} e]} { puts "skip control: $c" }
}
catch {gui::fit}
if {[catch {save_image -width 2400 $::env(PNG)} err]} { puts "SAVE_IMAGE_ERROR: $err" }
exit
