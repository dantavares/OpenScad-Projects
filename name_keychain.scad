// CONFIG
$fn=100;

keychainText = "Ana Carolina";
fontStyle = "Cooper Black:style=Regular";
fontSize = 10;

textHeight = 3;
backHeight = 3;
backPlateBorderSize = 2;
keychainHoleOffset = 0;
fillRadius = 1.5;             // preenche vãos internos (miolo do C, etc.)

// MODEL
difference() {
    union() {
        genBackPlateWithHole();
        genKeychainText();
    }
}

// MODEL PARTS
module genBackPlateWithHole() {
    difference() {
        genBackPlate();
        translate([(-3+keychainHoleOffset),(fontSize/2),-1]) cylinder(h=(backHeight+2),r=2);
    }
}

module genBackPlate() {
    linear_extrude(backHeight){
        offset(r=-fillRadius) offset(r=fillRadius)
            offset(r=backPlateBorderSize) genText();
    }
    
    hull(){
        translate([(-3+keychainHoleOffset),(fontSize/2),0]) cylinder(h=backHeight, r=4);
        translate([(2),(fontSize/2),0]) cylinder(h=backHeight, r=4);
    }
}

module genKeychainText(){
    color("red") translate([0,0,1.6]) linear_extrude(textHeight){ 
        genText();
    }
}

module genText() {
    text(keychainText, size=fontSize ,font=fontStyle);
}