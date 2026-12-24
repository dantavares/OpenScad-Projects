// CONFIG
$fn=100;

keychainText = "Ana";
fontStyle = "Goudy Heavyface Std:style=Regular";
fontSize = 10;

textHeight = 1;
backHeight = 1.5;
backPlateBorderSize = 2;
keychainHoleOffset = 0;
fillRadius = 1;       // preenche vãos internos (miolo do C, etc.)
cornerRadius = 1.5;   // arredondamento das bordas externas da placa (vista de cima)

edgeRadius = 1;     // arredondamento da borda superior da placa (< backHeight)
textEdgeRadius = 1; // arredondamento da borda superior das letras (< textHeight)
edgeSteps = 6;        // fatias do arredondamento (mais = mais liso, mais lento)

// MODEL
union() {
    genBackPlate();
    genKeychainText();
}

// Extrusão com borda superior arredondada (perfil de quarto de círculo)
module roundedExtrude(height, radius, steps) {
    baseH = height - radius;

    // parte reta (parede vertical)
    linear_extrude(baseH) children();

    // parte arredondada
    for (i = [0 : steps-1]) {
        z0 = radius * i / steps;
        z1 = radius * (i+1) / steps;
        zm = (z0 + z1) / 2;
        inset = radius - sqrt(radius*radius - zm*zm);
        overlap = (i < steps-1) ? 0.001 : 0;
        translate([0,0,baseH + z0])
            linear_extrude(z1 - z0 + overlap)
                offset(r=-inset) children();
    }
}

// MODEL PARTS
module plate2D() {
    difference() {
        offset(r=cornerRadius) offset(delta=-cornerRadius)
        offset(r=-fillRadius) offset(r=fillRadius)
        union() {
            offset(r=backPlateBorderSize) genText();
            hull() {
                translate([(-3+keychainHoleOffset),(fontSize/2)]) circle(r=4);
                translate([2,(fontSize/2)]) circle(r=4);
            }
        }
        translate([(-3+keychainHoleOffset),(fontSize/2)]) circle(r=2);
    }
}

module genBackPlate() {
    roundedExtrude(backHeight, edgeRadius, edgeSteps) plate2D();
}

module genKeychainText() {
    color("red") translate([0,0,backHeight])
        roundedExtrude(textHeight, textEdgeRadius, edgeSteps) genText();
}

module genText() {
    text(keychainText, size=fontSize, font=fontStyle);
}
