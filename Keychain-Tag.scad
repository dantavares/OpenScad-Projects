/* [Tag Settings] */
Tag_Height = 21;
Tag_Width = 62;
Tag_Thickness = 1;
Tag_Hole_Size = 8;
Tag_Color = "yellow"; // color
Text_Thickness = 1; //[1:100]
Text_Color = "red"; // color

/* [Top Text Settings] */
// Using ";" between text to create a multiline text
Top_Text = "BL 08 - Apto 103";
Top_Text_Font = "Black Han Sans:style=Regular";
Top_Text_Size = 5; //[1:100]

/* [Bottom Text Settings] */
// Set to blank to disable the bottom text
Bottom_Text = "";
Bottom_Text_Font = "Black Han Sans:style=Regular";
Bottom_Text_Size = 6; //[1:100]

/* [Hidden] */
Head_Length = 15;
Tag_Thickness_Extras = 1;

Tag_Total_Thickness = Bottom_Text == "" ? Text_Thickness + Tag_Thickness : Text_Thickness * 2 + Tag_Thickness + Tag_Thickness_Extras;
    
translate([0, 0, Tag_Total_Thickness - Text_Thickness]) {
    name(Top_Text, Top_Text_Size, Top_Text_Font);
}

if(Bottom_Text != "") {
    translate([0, 0, 0]) {
         rotate(180)
         mirror([1,0,0])
         name(Bottom_Text, Bottom_Text_Size, Bottom_Text_Font);
    }
}

color(Tag_Color) {
    difference() {
        body();
        translate([0, 0, Tag_Total_Thickness - Text_Thickness])
            cut_profile();
        if(Bottom_Text != "") {
            translate([0, 0, 0])
                cut_profile();
        }
    }

    difference() {
        translate([Tag_Width / 2 - Tag_Height / 2, 0, 0])
            head(); 
        translate([0, 0, Tag_Total_Thickness - Text_Thickness])
            cut_profile();
        if(Bottom_Text != "") {
            translate([0, 0, 0])
                cut_profile();
        }
    }
}
    

module head() {
    
    difference() {
        hull() {
            cylinder(d = Tag_Height, h = Tag_Total_Thickness, $fn = 50);
            translate([Head_Length, 0, 0])
                cylinder(d = Tag_Hole_Size + 4, h = Tag_Total_Thickness, $fn = 50);
        }
        translate([Head_Length, 0, 0])
            cylinder(d = Tag_Hole_Size, h = Tag_Total_Thickness, $fn = 50);
    }
}

module body() {
    
    rounded_rectangle(Tag_Width, Tag_Height, Tag_Total_Thickness);
}

module name(str, size, font) {

    color(Text_Color)
    linear_extrude(Text_Thickness)
    multiLineSplit(str, size, font);
}

module cut_profile() {
    
    rounded_rectangle(Tag_Width - 2, Tag_Height - 2, Text_Thickness);
}

module rounded_rectangle(width, height, thickness) {
    
    hull() {
        radius = height / 2;
        
        translate([-width / 2 + radius, 0, 0])
            cylinder(d = height, h = thickness, $fn = 50);
        translate([width / 2 - radius, 0, 0])
            cylinder(d = height, h = thickness, $fn = 50);
    }
}

module multiLine(lines, size, font){
    offsetY = len(lines) > 1 ?  size + 0.5 : size - 7;
    translate([0, len(lines) * offsetY / 4, 0])
      union(){
        for (i = [0 : len(lines)-1])
          translate([0 , -i * (size + 0.5), 0 ])
            text(lines[i], size, halign="center", valign="center", font = font);
      }
}

module multiLineSplit(line, size){
    sep_ix = search(match_value = ";",                  // search indices of newline chars
                    string_or_vector = line,
                    num_returns_per_match = 0)[0];          // search returns array of matches!
    
    lines_ix = [ for (i = [0:len(sep_ix)])                  // build slice tuples
        i == 0 && i == len(sep_ix) ? [0,len(line)-1] :      // no matches, return whole line
        i == 0 ? [0,sep_ix[i]-1] :                          // first slice
        i == len(sep_ix) ? [sep_ix[i-1]+1,len(line)-1] :    // last slice
        [sep_ix[i-1]+1,sep_ix[i]-1] ];                      // everything in between

    lines_str = [ for (i = [0:len(lines_ix)-1])             // reconstruct slices as strings
        str(chr([ for (j = [lines_ix[i][0]:lines_ix[i][1]]) ord(line[j]) ])) ];

    multiLine(lines_str, size);
}