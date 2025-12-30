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

module filleted_i_beam_prev(size, r, base) {
  difference() {
    polygon([
        [-size.x/2 - r, size.y/2 + base],
        [size.x/2 + r, size.y/2 + base],
        [size.x/2 + r, size.y/2],
        [size.x/2, size.y/2 - r],
        [size.x/2, -size.y/2 + r],
        [size.x/2 + r, -size.y/2],
        [size.x/2 + r, -size.y/2 - base],
        [-size.x/2 - r, -size.y/2 - base],
        [-size.x/2 - r, -size.y/2],
        [-size.x/2, -size.y/2 + r],
        [-size.x/2, size.y/2 - r],
        [-size.x/2 - r, size.y/2]
    ]);
    for (x = [-size.x/2 - r, size.x/2 + r]) {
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

assembly_clearance = 10;
flexure_height = 10;
flexure_thickness = 0.8;

paddle_post_size = [20, 20];
paddle_post_r = 2.8;
paddle_post_height = assembly_clearance + flexure_height;
paddle_plug_offset = 2.8;
paddle_plug_depth = 10;
paddle_plug_chamfer = 1;
paddle_center_separation = 48;

paddle_flexure_length = 50;
paddle_flexure_fillet_r = 3;

connecting_beam_width = 5.2;

pendulum_beam_length = 88;
pendulum_weight_size = 12;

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

module paddle_assembly() {
  // The two posts and paddle flexures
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
              r=paddle_flexure_fillet_r,
              base=epsilon);
        }
      }
    }
  }

  beam_post_distance = paddle_post_size.y/2 + paddle_flexure_length;
  // connecting beam
  linear_extrude(flexure_height) {
    translate([0, beam_post_distance + connecting_beam_width/2]) {
      rounded_rectangle(
          [paddle_center_separation + paddle_post_size.x, connecting_beam_width],
          paddle_post_r);
    }
    // pendulum.
    translate([0, beam_post_distance - pendulum_beam_length/2]) {
      filleted_i_beam(
          size=[flexure_thickness, pendulum_beam_length],
          r=paddle_flexure_fillet_r,
          base=epsilon);
      translate([0, -(pendulum_beam_length + pendulum_weight_size)/2]) {
        rounded_rectangle([pendulum_weight_size, pendulum_weight_size], paddle_post_r);
      }
    }
  }
  // finger piece
  translate([0, finger_piece_length + beam_post_distance + connecting_beam_width, 0]) {
    mirror([0, 1, 0]) {
      finger_piece(
          size=[finger_piece_width, finger_piece_length],
          r=paddle_post_r,
          h=flexure_height,
          base=epsilon);
    }
  }
}

base_structure_offset = 8;
crush_clearance = 0.4;


module base_assembly() {
  // A cuboid that covers all elements with a base_structure_offset padding.
  base_width = paddle_center_separation + paddle_post_size.x + 2*base_structure_offset;
  // This includes the finger piece.
  // base_length = pendulum_beam_length + pendulum_weight_size + connecting_beam_width + finger_piece_length + 2*base_structure_offset;
  // This excludes the finger piece.
  base_length = pendulum_beam_length + pendulum_weight_size + connecting_beam_width + 2*base_structure_offset;
  base_depth = paddle_plug_depth + base_structure_offset;
  // This includes the finger piece.
  // offset_y = paddle_post_size.y/2 + paddle_flexure_length + connecting_beam_width + finger_piece_length + base_structure_offset;
  // This excludes the finger piece.
  offset_y = paddle_post_size.y/2 + paddle_flexure_length + connecting_beam_width + base_structure_offset;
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
}

// paddle_assembly();

// To debug fit
// #translate([0, 0, paddle_post_height]) {
//   mirror([0, 0, 1]) {
//     paddle_assembly();
//   }
// }

base_assembly();
