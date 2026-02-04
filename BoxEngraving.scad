// License: CC-BY-NC-SA 4.0 (Creative Commons Attribution-NonCommercial-ShareAlike)
// See https://creativecommons.org/licenses/by-nc-sa/4.0/ for details
// 
// Commercial printing and sales require a Seller License
include <BOSL2/shapes3d.scad>
include <BOSL2/std.scad>

// clang-format off

/* [Render] */
// Generates a box with lid
box_with_lid = true;
// Enables the watermark of internal separators on top of the lid
lid_watermark = false;

// Enables lid image engraving
lid_engraving_enabled = true;
// Image to engrave to lid (By default MakerWorld logo)
lid_engraving_file = "default.svg";
lid_engraving_scale = 1;//[0.1:0.01:2]
lid_engraving_rotation = 0;//[0:1:360]
lid_engraving_x_offset = 0;//[-220:0.1:220]
lid_engraving_y_offset = 0;//[-220:0.1:220]

box_color="#0000FF";// color
box_separators_color="#0000FF";// color
lid_color="#0000FF";// color
engraving_color="#FFFFFF";// color

/* [Box Variables] */
box_dimensions_are_external = true;
box_length = 150;// [40:0.1:220]
box_width = 150;// [30:0.1:220]
// If enabled the value defined by "box height" is the total height of the box + lid
box_height_is_total = false;
box_height = 32;// [20:0.1:200]
corner_radius = 4;// [0:0.25:20]
wall_thickness = 4;// [2:0.25:6]
internal_wall_thickness = 1;// [0.5:0.25:4]
bottom_thickness = 2;// [1:0.25:5]

/* [Rows and Columns] */

rows = 4;// [1:8]
columns = 4;// [1:8]

// Enables advanced spans definition
spans_advanced = false;
// Advanced span definition for each block: xcell, ycell, xspan, yspan.
span_config = "1,1,2,1 - 3,1,2,1 - 1,4,2,1 - 3,4,2,1, - 2,2,2,2";


/* [Rows and Columns - Presets] */

// Enable rendering of presets. Overrides any customization made in "Rows and columns" section
enable_presets = false;
presets = 0;// [0: Grid 4x4 (top & bottom split-span), 1: Grid 4x4 (center and corner span), 2: Grid 5x5 (brick wall)]

/* [Lid Variables] */
lid_height = 10;// [7:0.5:15]
lid_walls_thickness = 2;// [1:0.25:5]
// Defines the tolerance between the lid and the box connector
lid_tolerance = 0.275;// [0:0.025:1]
lid_separators_watermark = 0.2;// [0:0.1:0.5]

// clang-format on

/* [Hidden] */
presets_list = [
    [ 4, 4, "1,1,2,1 - 3,1,2,1 - 1,4,2,1 - 3,4,2,1, - 2,2,2,2" ],
    [ 4, 4, "1,1,2,1 - 1,1,1,2 - 3,1,2,1 - 4,1,1,2 - 1,3,1,2 - 1,4,2,1 - 3,4,2,1 - 4,3,1,2 - 2,2,2,2" ],
    [ 5, 5, "1,1,2,1 - 3,1,2,1 - 2,2,2,1 - 4,2,2,1 - 1,3,2,1 - 3,3,2,1 - 2,4,2,1 - 4,4,2,1 - 1,5,2,1 - 3,5,2,1" ],
];
translate_x_offset = 20;
lid_secure_size = [ 9, 3, 1.5 ];
lid_secure_slice = 0.4;
global_fn = 32;
$fn = global_fn;
lid_conn_thickness = (wall_thickness / 2) - lid_tolerance;
lid_offset = box_width + (wall_thickness * 2) + translate_x_offset;
wall_multiply = box_dimensions_are_external ? 2 : 0;
final_box_w = box_width - (wall_thickness * wall_multiply);
final_box_l = box_length - (wall_thickness * wall_multiply);

final_rows = enable_presets ? presets_list[presets][0] : rows;
final_columns = enable_presets ? presets_list[presets][1] : columns;
span_data = enable_presets ? presets_list[presets][2] : span_config;
spans_advanced_render = spans_advanced || enable_presets;
cleaned_span_config = str_replace_char(span_data, " ", "");
group_strings = str_split(cleaned_span_config, "-");
spans = [for (group = group_strings)[for (num = str_split(group, ",")) parse_int(str_strip(num))]];

final_box_h = box_height_is_total && box_with_lid ? box_height-lid_height : box_height;

box(box_with_lid);
if (box_with_lid)
{
    lid();
}

/*******************************************************/
// Main Design Modules
/*******************************************************/
// These modules handle the overall structure creation:
// - box(): Creates the main box body with optional lid connector
// - lid(): Creates the removable snap-on lid with optional engraving
// Main box module
// Creates the outer box structure with optional lid connector rails
module box(has_lid = false)
{
    union()
    {

        // Create the main box body
        color(box_color) _round_box([ final_box_w, final_box_l, final_box_h ], bottom = bottom_thickness,
                                    wall = wall_thickness, radius = corner_radius);

        // If a lid is requested, create connector rails for the lid to snap onto
        if (has_lid)
        {
            translate([ lid_conn_thickness + lid_tolerance * 2, lid_conn_thickness + lid_tolerance * 2, 0 ])
                _round_box([ final_box_w, final_box_l, final_box_h + lid_height - lid_walls_thickness - lid_tolerance ],
                           bottom = bottom_thickness / 2, wall = lid_conn_thickness, radius = corner_radius,
                           colors = [ box_color, box_color ]);
            // Create snap-on securing tabs/clips on the box for lid attachment
            translate([
                (wall_thickness / 2) + lid_tolerance, (wall_thickness / 2) + lid_tolerance,
                final_box_h + (lid_height / 2) - (lid_secure_size.z)
            ]) color(box_color) _lid_secure(width = final_box_w + (lid_conn_thickness * 2),
                                            length = final_box_l + (lid_conn_thickness * 2), size = lid_secure_size,
                                            radius = corner_radius);
        }

        // Create internal separators/dividers based on grid configuration
        separators_cfg =
            has_lid ? [ final_box_w, final_box_l, final_box_h + lid_height - lid_walls_thickness - lid_tolerance ]
                    : [ final_box_w, final_box_l, final_box_h ];

        translate([ wall_thickness, wall_thickness, 0 ]) color(box_separators_color)
            _box_separators(separators_cfg, wall = internal_wall_thickness, split = [ final_columns, final_rows ],
                            span = spans_advanced_render ? spans : []);
    }
}

// Lid module
// Creates the removable snap-on cover with optional watermark and engraving
module lid()
{
    lid_wall_thickness = (wall_thickness / 2);
    difference()
    {
        // Create the main lid structure
        translate([ lid_offset, 0, 0 ]) color(lid_color) _round_box(
            [ final_box_w + wall_thickness, final_box_l + wall_thickness, lid_height ], bottom = lid_walls_thickness,
            wall = lid_wall_thickness, radius = corner_radius, colors = [ [ 0, 1, 0 ], [ 0, 0.5, 0 ] ]);
        // Remove the negative space for snap-on securing tabs to interlock with box
        translate([
            lid_wall_thickness + lid_offset + lid_tolerance, (wall_thickness / 2) + lid_tolerance,
            (lid_height / 2) + (lid_secure_size.z)
        ]) color(lid_color)
            _lid_secure(width = final_box_w + (lid_conn_thickness * 2), length = final_box_l + (lid_conn_thickness * 2),
                        size = lid_secure_size, radius = corner_radius);
        // Optional: Create a shallow watermark of internal separators on the lid surface
        if (lid_watermark)
        {
            translate([ lid_offset + wall_thickness, wall_thickness, 0 ])
                _box_separators([ final_box_w, final_box_l, lid_separators_watermark ], wall = internal_wall_thickness,
                                split = [ final_columns, final_rows ], span = spans_advanced_render ? spans : []);
        }
        // Optional: Engrave custom SVG image or logo on the lid surface
        if (lid_engraving_enabled)
        {
            translate([
                lid_offset + (final_box_w / 2) + lid_engraving_x_offset, (final_box_l / 2) + lid_engraving_y_offset, 0
            ]) color(engraving_color) resize([ (final_box_w * 0.95) * lid_engraving_scale, 0, 0 ], auto = true)
                rotate([ 0, 0, lid_engraving_rotation ]) mirror([ 1, 0, 0 ])
                    linear_extrude(lid_separators_watermark) import(file = lid_engraving_file, center = true);
        }
    }
}

/*******************************************************/
// Build Helper Modules
/*******************************************************/
// Low-level building blocks used by main modules:
// - _round_box(): Creates a box with rounded corners
// - _box_separators(): Creates the grid of internal walls/dividers
// - _lid_secure_component(): Creates a single snap tab
// - _lid_secure(): Creates all snap tabs around the lid perimeter
// Helper module: Creates a box with rounded corners
// s: [width, length, height]
// bottom: thickness of the bottom floor
// wall: thickness of the side walls
// radius: corner radius for rounding
// colors: [outer color, inner cavity color]
module _round_box(s = [ 40, 30, 30 ], bottom = 2, wall = 2, radius = 5, colors = [ [ 0, 0, 1 ], [ 0, 0, 0.5 ] ])
{
    remove_radius = (radius - wall) <= 0 ? 1 : radius - wall;
    difference()
    {
        // Create the solid outer shape with rounded corners
        color(colors.x) cuboid([ s.x + wall * 2, s.y + wall * 2, s.z ], anchor = LEFT + FRONT + BOTTOM,
                               edges = [ FRONT + LEFT, FRONT + RIGHT, BACK + LEFT, BACK + RIGHT ], rounding = radius,
                               teardrop = false);
        // Carve out the interior cavity
        translate([ wall, wall, bottom ]) color(colors.y)
            cuboid([ s.x, s.y, s.z ], anchor = LEFT + FRONT + BOTTOM,
                   edges = [ FRONT + LEFT, FRONT + RIGHT, BACK + LEFT, BACK + RIGHT ], rounding = remove_radius,
                   teardrop = false);
    }
}

// Helper module: Creates the internal grid separators (dividing walls)
// s: [width, length, height] of the box interior
// wall: thickness of the separator walls
// split: [number of columns, number of rows] for the grid
// span: array of spans to remove walls [[x, y, span_x, span_y], ...]
module _box_separators(s = [ 40, 30, 30 ], wall = 1, split = [ 2, 2 ], span = [])
{
    x_walls = split.x - 1;  // Number of vertical separator walls needed
    y_walls = split.y - 1;  // Number of horizontal separator walls needed

    // Calculate the size of each cell based on total space and wall thickness
    cell_size_x = (s.x - (x_walls * wall)) / split.x;
    cell_size_y = (s.y - (y_walls * wall)) / split.y;

    wall_adjust = 0.2;  // Small offset to prevent z-fighting
    difference()
    {
        union()
        {
            // Create vertical separator walls (dividing left-right columns)
            if(x_walls>0){
                for (i = [1:x_walls])
                {
                    translate([ cell_size_x * i + wall * (i - 1), -wall_adjust, 0 ])
                        cube([ wall, s.y + (wall_adjust * 2), s.z ], center = false);
                }
            }
            // Create horizontal separator walls (dividing top-bottom rows)
            if(y_walls>0){
                for (j = [1:y_walls])
                {
                    translate([ -wall_adjust, cell_size_y * j + wall * (j - 1), 0 ])
                        cube([ s.x + (wall_adjust * 2), wall, s.z ], center = false);
                }
            }
        }
        // Remove walls where spans are defined (creates larger compartments)
        // Each span combines adjacent cells by removing the separating walls
        for (v = span)
        {
            translate_x = (v[0] - 1);
            translate_y = (v[1] - 1);
            wall_x = wall * (v[2] - 1);
            wall_y = wall * (v[3] - 1);
            translate(
                [ cell_size_x * translate_x + wall * translate_x, cell_size_y * translate_y + wall * translate_y, 0 ])
                cube([ cell_size_x * v[2] + wall_x, cell_size_y * v[3] + wall_y, s.z + 10 ], center = false);
        }
    }
}

// Helper module: Creates a single snap-on tab/clip component
// size: [length, width, height] of the tab
// radius: radius of the tab corners
// upper_slice: height of the top part to remove for snap mechanism
module _lid_secure_component(size = [ 9, 3, 1.6 ], radius = 3, upper_slice = 0.4)
{
    new_y = size.y - radius;
    new_x = size.x - radius;
    translate([ size.x / 2, 0, 0 ]) scale([ 1, 1, size.z / radius ]) difference()
    {
        // Create the rounded tab shape using a hull of corner spheres
        hull()
        {
            translate([ new_x / 2, new_y / 2, 0 ]) sphere(d = radius, $fn = global_fn);
            translate([ -new_x / 2, new_y / 2, 0 ]) sphere(d = radius, $fn = global_fn);
            translate([ -new_x / 2, -new_y / 2, 0 ]) sphere(d = radius, $fn = global_fn);
            translate([ new_x / 2, -new_y / 2, 0 ]) sphere(d = radius, $fn = global_fn);
        }
        // Cut away the bottom part
        translate([ 0, 0, -radius / 2 ]) cube([ size.x, size.y, radius ], center = true);
        // Cut away the top part to create the snap-on mechanism
        translate([ 0, 0, radius - upper_slice ]) cube([ size.x, size.y, radius ], center = true);
    }
}

// Helper module: Creates all snap-on tabs around the box/lid perimeter
// width: total width of the box
// length: total length of the box
// total_w: number of tabs along the width
// total_l: number of tabs along the length
// size: [length, width, height] of each tab
// radius: corner radius of tabs
module _lid_secure(width, length, total_w = 2, total_l = 3, size = [ 9, 3, 1.6 ], radius = 3)
{
    spacing_w = ((width - radius * 2) - (size.x * total_w)) / (total_w + 1);
    spacing_l = ((length - radius * 2) - (size.x * total_l)) / (total_l + 1);
    force_inside = 0.1;  // Small offset to ensure tabs are properly embedded
    // Create snap tabs along the width (left and right sides)
    translate([ radius, 0, 0 ]) for (step = [1:total_w])
    {
        translate_x = (spacing_w * step) + (size.x * (step - 1));
        translate_y = length;
        // Front width tabs
        translate([ translate_x, 0 + force_inside, 0 ]) rotate(a = [ 90, 0, 0 ]) _lid_secure_component();
        // Back width tabs (mirrored)
        mirror([ 0, 1, 0 ]) translate([ translate_x, -translate_y + force_inside, 0 ]) rotate(a = [ 90, 0, 0 ])
            _lid_secure_component();
    }

    // Create snap tabs along the length (top and bottom sides)
    translate([ 0, radius, 0 ]) rotate(a = [ 0, 0, 90 ]) for (step = [1:total_l])
    {
        translate_x = (spacing_l * step) + (size.x * (step - 1));
        translate_y = width;
        // Left length tabs
        translate([ translate_x, 0 - force_inside, 0 ]) rotate(a = [ 270, 0, 0 ]) _lid_secure_component();
        // Right length tabs (mirrored)
        mirror([ 0, 1, 0 ]) translate([ translate_x, translate_y - force_inside, 0 ]) rotate(a = [ 270, 0, 0 ])
            _lid_secure_component();
    }
}