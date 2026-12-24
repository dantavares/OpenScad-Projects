// CONFIG
$fn=100;

keychainText = "Daniel R";
fontStyle = "Goudy Heavyface Std:style=Regular";
fontSize = 10;
letterSpacing = 1; 

textHeight = 9;
backHeight = 10;
backPlateBorderSize = 2;
keychainHoleOffset = 0;
fillRadius = 1.8;                   // preenche vãos internos (miolo do C, etc.)

// FURO DO LÁPIS
pencilHoleDiameter = 7.8;           // diâmetro do furo (tolerância 0.1)
pencilZ = backHeight/2;             // altura do eixo do furo (centro da placa)
pencilY = -1 + (fontSize/2);      // posição do eixo do furo no meio das letras

// MODEL
difference() {
    union() {
        genBackPlate();
        genKeychainText();
    }
    genPencilHole();
}

module genPencilHole() {
    translate([-100, pencilY, pencilZ])
        rotate([0,90,0])
            cylinder(h = 1000, d = pencilHoleDiameter);
}

module genBackPlate() {
    linear_extrude(backHeight){
        offset(r=-fillRadius) offset(r=fillRadius)
            offset(r=backPlateBorderSize) genText();
    }
}

module genKeychainText(){
    color("red") translate([0,0,1.6]) linear_extrude(textHeight){ 
        genText();
    }
}

module genText() {
    text(keychainText, size=fontSize, font=fontStyle, spacing=letterSpacing);
}