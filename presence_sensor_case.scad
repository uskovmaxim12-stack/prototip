// Temporary build source for corrected demonstration enclosure.
// The final main-branch change will contain ONLY the generated STL.
$fn=48;
W=79.4; D=64.2; wall=2.4; floor_t=2.4; base_h=31.6;
corner_r=4; Rin=corner_r-wall;
lid_t=2.4; lid_clr=0.30; lip_h=3.5; lip_t=1.6;
led_x=W-16; led_zc=16; led_pitch=10;

module rrect(w,d,h,r){
  linear_extrude(height=h) hull()
    for(x=[r,w-r]) for(y=[r,d-r]) translate([x,y]) circle(r=r);
}

module led_snap_ring(){
  // Split spring ring: 5 mm LED body presses through a 4.85 mm opening.
  rotate([-90,0,0]) difference(){
    cylinder(d=7.8,h=2.2);
    translate([0,0,-0.1]) cylinder(d=4.85,h=2.4);
    for(a=[0:90:270])
      rotate([0,0,a]) translate([0,-0.42,-0.1]) cube([4.2,0.84,2.4]);
  }
}

module base(){
  difference(){
    rrect(W,D,base_h,corner_r);
    translate([wall,wall,floor_t])
      rrect(W-2*wall,D-2*wall,base_h,Rin);
    // Three circular 5.2 mm LED openings, with outer flange recess.
    for(i=[-1:1]) translate([led_x,0,led_zc+i*led_pitch]){
      rotate([-90,0,0]) translate([0,0,-0.1])
        cylinder(d=5.2,h=wall+0.2);
      rotate([-90,0,0]) translate([0,0,-0.01])
        cylinder(d=6.4,h=0.85);
    }
    // Engraved zone names beside the LEDs: red/top, yellow/middle, green/bottom.
    translate([34,0.45,26]) rotate([90,0,0])
      linear_extrude(height=0.55)
        text("БЛИЖНЯЯ ЗОНА",size=2.2,halign="center",valign="center",
             font="DejaVu Sans:style=Bold",spacing=1.0);
    translate([34,0.45,16]) rotate([90,0,0])
      linear_extrude(height=0.55)
        text("СРЕДНЯЯ ЗОНА",size=2.2,halign="center",valign="center",
             font="DejaVu Sans:style=Bold",spacing=1.0);
    translate([34,0.45,6]) rotate([90,0,0])
      linear_extrude(height=0.55)
        text("ДАЛЬНЯЯ ЗОНА",size=2.2,halign="center",valign="center",
             font="DejaVu Sans:style=Bold",spacing=1.0);
  }
  // Retaining rings overlap the inner wall by 0.4 mm so they are integral.
  for(i=[-1:1])
    translate([led_x,wall-0.4,led_zc+i*led_pitch]) led_snap_ring();
}

module lid_geometry(){
  lw=W-2*wall-2*lid_clr;
  ld=D-2*wall-2*lid_clr;
  lr=max(Rin-lid_clr,0.4);
  union(){
    rrect(W,D,lid_t,corner_r);
    translate([wall+lid_clr,wall+lid_clr,-lip_h])
      difference(){
        rrect(lw,ld,lip_h+0.01,lr);
        translate([lip_t,lip_t,-0.1])
          rrect(lw-2*lip_t,ld-2*lip_t,lip_h+0.3,max(lr-lip_t,0.3));
      }
  }
}

module lid_print(){
  translate([0,0,lip_h]) difference(){
    lid_geometry();
    // Recessed Russian label, not raised block lettering.
    translate([W/2,D/2,lid_t-0.45])
      linear_extrude(height=0.6)
        text("ДАТЧИК ПРИСУТСТВИЯ",size=4.0,halign="center",
             valign="center",font="DejaVu Sans:style=Bold",spacing=1.0);
  }
}

// No USB/power cutouts, no unused board/radar mounts, no test strip.
base();
translate([W+8,0,0]) lid_print();
