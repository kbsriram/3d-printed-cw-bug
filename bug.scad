$fn = 120;

epsilon = 0.01;

module rounded_rectangle(size, r) {
  hull() {
    for (x = [-size.x/2 + r, size.x/2 - r]) {
      for (y = [-size.y/2 + r, size.y/2 - r]) {
        translate([x, y]) {
          circle(r=r);
        }
      }
    }
  }
}

module filleted_t_beam(size, r, base) {
  difference() {
    polygon([
        [-size.x/2 - r, size.y + base],
        [size.x/2 + r, size.y + base],
        [size.x/2 + r, size.y],
        [size.x/2, size.y - r],
        [size.x/2, -base],
        [-size.x/2, -base],
        [-size.x/2, size.y - r],
        [-size.x/2 - r, size.y]
    ]);
    for (x = [-size.x/2 - r, size.x/2 + r]) {
        translate([x, size.y - r]) {
          circle(r=r);
      }
    }
  }   
}

module filleted_i_beam(size, r, base) {
  for (m = [0, 1]) {
    mirror([0, m, 0]) {
      filleted_t_beam([size.x, size.y/2], r, base);
    }
  }
}

module chamfered_cube(
    size, r, h, c, groove=false, n_lgrooves=3, n_wgrooves=2, groove_r=0.3) {
  difference() {
    hull() {
      linear_extrude(h) {
        rounded_rectangle(size, r);
      }
      translate([0, 0, h]) {
        linear_extrude(c) {
          rounded_rectangle(size - [c, c], r);
        }
      }
    }
    if (groove) {
      translate([0, 0, -epsilon]) {
        linear_extrude(h + c + 2 * epsilon) {
          lstep = size.x/(1 + n_lgrooves);
          for (x = [1:n_lgrooves]) {
            for (y = [-size.y/2, size.y/2]) {
              translate([x * lstep - size.x/2, y]) {
                circle(r=groove_r);
              }
            }
          }

          wstep = size.y/(1 + n_wgrooves);
          for (y = [1:n_wgrooves]) {
            for (x = [-size.x/2, size.x/2]) {
              translate([x, y * wstep - size.y/2]) {
                circle(r=groove_r);
              }
            }
          }
        }
      }
    }
  }
}

module post_with_plug(post_size, post_r, post_height, plug_offset, plug_height, plug_chamfer, groove=false, n_lgrooves=2, n_wgrooves=2, groove_r=0.8) {
  chamfered_cube(size=post_size, r=post_r, h=post_height, c=plug_offset);
  remaining_height = plug_height - plug_offset - plug_chamfer;
  translate([0, 0, post_height + plug_offset - epsilon]) {
    chamfered_cube(post_size - [plug_offset, plug_offset],
                   post_r,
                   remaining_height + epsilon,
                   plug_chamfer,
                   groove=groove,
                   n_lgrooves=n_lgrooves,
                   n_wgrooves=n_wgrooves,
                   groove_r=groove_r);
  }
}

// ------------------
// Note: the posts, springs and paddles are printed upside-down.

assembly_clearance = 2;
flexure_height = 10;
flexure_thickness = 0.8;

paddle_post_r = 5;
paddle_post_height = assembly_clearance + flexure_height;
paddle_plug_offset = 2.8;
paddle_plug_depth = 10;
paddle_plug_chamfer = 1;
paddle_center_separation = 48;

paddle_flexure_length = 45;
paddle_flexure_fillet_r = 8;
paddle_post_size = [25, 3 * paddle_post_r];

u_spring_fillet_r = 3;
u_spring_leg_a = 28 + 2 * u_spring_fillet_r;
u_spring_leg_b = 15 + 2 * u_spring_fillet_r;
u_spring_bridge_leg_separation = 3;
u_spring_bridge_whip_separation = 3;
u_spring_whip_fillet_r = 1;
whip_thickness = 4;
whip_length = 80;
whip_post_clearance = 1.2;


connecting_beam_width = 5.2;

pendulum_beam_length = 88;
pendulum_weight_size = 12;
pendulum_weight_r = 3;

finger_piece_width = 4.8;
finger_piece_length = 24;

module finger_piece(size, r, h, base) {
  linear_extrude(h) {
    translate([0, size.x/2]) {
      filleted_t_beam(size - [0, size.x/2], r, base);
      circle(r=size.x/2);
    }
  }
  hull() {
    linear_extrude(h) {
      translate([0, size.y - size.x]) {
        circle(r=size.x/2);
      }
    }
    linear_extrude(h + (size.y - size.x)/3) {
      translate([0, size.x/2]) {
        circle(r=size.x/2);
      }
    }
  }
}

module u_spring() {
  // The junction is at the origin.

  // leg A
  leg_a_offset_y = -u_spring_leg_a/2;
  translate([0, leg_a_offset_y]) {
    filleted_i_beam(
      size=[flexure_thickness, u_spring_leg_a],
      r=u_spring_fillet_r,
      base=epsilon);
  }

  // bridge between legA and leg B
  bridge_length =
      u_spring_bridge_leg_separation
      + 2 * flexure_thickness
      + 6 * u_spring_fillet_r;
  bridge_offset_x = bridge_length/2 - 2 * u_spring_fillet_r;
  bridge_offset_y = -u_spring_leg_a - u_spring_fillet_r;
  translate([bridge_offset_x, bridge_offset_y]) {
    rounded_rectangle(size=[bridge_length, 2 * u_spring_fillet_r], r=u_spring_fillet_r);
  }

  // leg B
  leg_b_offset_y = u_spring_leg_b/2 - u_spring_leg_a;
  leg_b_offset_x = 2 * u_spring_fillet_r + flexure_thickness + u_spring_bridge_leg_separation;
  translate([leg_b_offset_x, leg_b_offset_y]) {
    filleted_i_beam(
      size=[flexure_thickness, u_spring_leg_b],
      r=u_spring_fillet_r,
      base=epsilon);
  }

  // bridge between legB and whip
  whip_bridge_length =
      u_spring_bridge_whip_separation
      + 2 * flexure_thickness
      + 4 * u_spring_fillet_r
      + 2 * u_spring_fillet_r;
  whip_bridge_offset_x = leg_b_offset_x + whip_bridge_length/2 - 2*u_spring_fillet_r;
  whip_bridge_offset_y = u_spring_fillet_r - (u_spring_leg_a - u_spring_leg_b);
  translate([whip_bridge_offset_x, whip_bridge_offset_y]) {
    rounded_rectangle(size=[whip_bridge_length, 2 * u_spring_fillet_r], r=u_spring_fillet_r);
  }

  // whip
  whip_offset_x =
      whip_bridge_offset_x + (whip_bridge_length - whip_thickness)/2
      - (u_spring_whip_fillet_r + u_spring_fillet_r);
  whip_offset_y = whip_length/2 - whip_bridge_offset_y + u_spring_fillet_r;
  translate([whip_offset_x, -whip_offset_y]) {
    filleted_i_beam(
      size=[whip_thickness, whip_length],
      r=u_spring_whip_fillet_r,
      base=epsilon);
  }

  // weight
  translate([whip_offset_x, -whip_offset_y - (whip_length + pendulum_weight_size)/2]) {
    rounded_rectangle(size=[pendulum_weight_size, pendulum_weight_size],
      r=pendulum_weight_r);
  }
}

module paddle_assembly() {
  for (x = [-paddle_center_separation/2, paddle_center_separation/2]) {
    translate([x, 0, 0]) {
      post_with_plug(
          post_size=paddle_post_size,
          post_r=paddle_post_r,
          post_height=paddle_post_height,
          plug_offset=paddle_plug_offset,
          plug_height=paddle_plug_depth,
          plug_chamfer=paddle_plug_chamfer);
      linear_extrude(flexure_height) {
        translate([0, (paddle_post_size.y + paddle_flexure_length)/2]) {
          filleted_i_beam(
              size=[flexure_thickness, paddle_flexure_length],
              r=paddle_post_r,
              base=epsilon);
        }
      }
    }
  }

  spring_offset_x = (
    flexure_thickness * 2
    + (3 * u_spring_fillet_r)
    + (2 * u_spring_whip_fillet_r)
    + u_spring_bridge_leg_separation
    + u_spring_bridge_whip_separation
    + whip_thickness
    - paddle_center_separation/2
    + paddle_post_size.x/2
    + whip_post_clearance
  );
  spring_offset_y = paddle_flexure_length + paddle_post_size.y/2;

  linear_extrude(flexure_height) {
    translate([spring_offset_x, spring_offset_y]) {
      mirror([1, 0, 0]) {
        u_spring();
      }
    }
  }

  // Add the moving carriage.
  carriage_len =
      2 * flexure_thickness
      + 3 * paddle_flexure_fillet_r
      + paddle_center_separation;
  carriage_offset_y =
      paddle_flexure_fillet_r
      + paddle_post_size.y/2
      + paddle_flexure_length
      ;
  linear_extrude(flexure_height) {
    translate([0, carriage_offset_y]) { 
      rounded_rectangle(
        size=[carriage_len, 2 * paddle_flexure_fillet_r],
        r=paddle_flexure_fillet_r);
    }
  }

  // finger piece
  translate([0, carriage_offset_y + paddle_flexure_fillet_r + finger_piece_length, 0]) {
    mirror([0, 1, 0]) {
      finger_piece(
        size=[finger_piece_width, finger_piece_length],
        r=paddle_post_r,
        h=flexure_height,
        base=epsilon);
    }
  }
}

end_stop_size = 10;
end_stop_r = 1;
end_stop_offset = 5;
base_structure_offset = end_stop_size + 2 * end_stop_offset;
base_depth_offset = 3;
crush_clearance = 0.4;

hole_diameter = 3;

module end_stop() {
  difference() {
    shrink = end_stop_size/(end_stop_size + 2 * end_stop_r);
    union() {
      linear_extrude(assembly_clearance, scale=shrink) {
        rounded_rectangle(
          size=[end_stop_size + 2 * end_stop_r, end_stop_size + 2 * end_stop_r], r=end_stop_r/shrink);
      }
      translate([0, 0, assembly_clearance - epsilon]) {
        linear_extrude(flexure_height) {
          rounded_rectangle(
            size=[end_stop_size, end_stop_size], r=end_stop_r);
        }
      }
    }
    translate([0, 0, assembly_clearance + end_stop_size/2]) {
      rotate([0, 90, 0]) {
        linear_extrude(2 * end_stop_size, center=true) {
          circle(d=hole_diameter);
          translate([-hole_diameter/(2 * sqrt(2)), 0]) {
            rotate(45) {
              square(hole_diameter/2, center=true);
            }
          }
        }
      }
    }
  }
}

module base_assembly() {
  // A cuboid that covers all elements with a base_structure_offset padding.
  base_width = paddle_center_separation + paddle_post_size.x + 2*base_structure_offset;
  // This includes the finger piece.
  // base_length = pendulum_beam_length + pendulum_weight_size + connecting_beam_width + finger_piece_length + 2*base_structure_offset;
  // This excludes the finger piece.
  base_length = 2 * paddle_flexure_fillet_r + whip_length + pendulum_weight_size
                + (u_spring_leg_a - u_spring_leg_b);

  base_depth = paddle_plug_depth + base_depth_offset;
  // This includes the finger piece.
  // offset_y = paddle_post_size.y/2 + paddle_flexure_length + connecting_beam_width + finger_piece_length + base_structure_offset;
  // This excludes the finger piece.
  offset_y = paddle_post_size.y/2 + paddle_flexure_length + 2 * paddle_flexure_fillet_r;
  difference() {
    translate([0, offset_y - base_length/2, -base_depth]) {
      linear_extrude(base_depth) {
        rounded_rectangle(size=[base_width, base_length], r=paddle_post_r);
      }
    }

    // Create holes by inverting the posts, adding clearance and crush ribs.
    for (x = [-paddle_center_separation/2, paddle_center_separation/2]) {
      translate([x, 0, paddle_post_height]) {
        mirror([0, 0, 1]) {
          post_with_plug(
              post_size=paddle_post_size + [2 * crush_clearance, 2 * crush_clearance],
              post_r=paddle_post_r,
              post_height=paddle_post_height + crush_clearance,
              plug_offset=paddle_plug_offset,
              plug_height=paddle_plug_depth,
              plug_chamfer=paddle_plug_chamfer,
              groove=true,
              n_lgrooves=2,
              n_wgrooves=2,
              // + 0.2 gave a hard to push, though very solid fit.
              groove_r=crush_clearance + 0);
        }
      }
    }
  }

  end_stop_offset_y =
      paddle_post_size.y/2
      + paddle_flexure_fillet_r
      + paddle_flexure_length;
  end_stop_offset_x =
      paddle_center_separation/2
      + paddle_post_size.x/2
      + end_stop_size/2
      + end_stop_offset;
  for (x=[-end_stop_offset_x, end_stop_offset_x]) {
    translate([x, end_stop_offset_y, -epsilon]) {
      end_stop();
    }
  }
}

// To debug and visualize the paddle within the base
// translate([0, 0, paddle_post_height]) {
//   mirror([1, 0, 0]) {
//     mirror([0, 0, 1]) {
//       paddle_assembly();
//     }
//   }
// }

// Uncomment one of these to get the base or the
// paddle assembly.
paddle_assembly();
// base_assembly();
