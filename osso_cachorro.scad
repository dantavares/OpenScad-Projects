// =====================================================
//  Brinquedo de cachorro - Osso com nome personalizado
//  OpenSCAD - paramétrico
// =====================================================

/* [Nome] */
nome            = "Luna";
// "relevo" = letras saltadas | "gravado" = letras afundadas
modo_texto      = "gravado"; // [relevo, gravado]
fonte           = "Lucy Said Ok Personal Use:style=Italic";
altura_texto    = 1;   // altura do relevo ou profundidade da gravação (mm)
// 0 = automático (ajusta ao tamanho da haste)
tamanho_texto   = 18;
espacamento     = 1.0;   // espaçamento entre letras

/* [Osso] */
comprimento     = 100;   // comprimento total (mm)
largura_haste   = 24;    // largura da parte central (mm)
raio_lobo       = 15;    // raio das "bolotas" das pontas (mm)
afastamento_lobo= 0.75;  // quanto os lobos se afastam do centro (fração do raio)
espessura       = 18;    // altura total do osso (mm)
raio_borda      = 5;     // arredondamento das bordas superior/inferior (mm)
raio_concordancia = 6;   // suavização das quinas internas haste/lobo (mm)


/* [Furo para corda] */
// "nenhum" | "longitudinal" = atravessa o osso de ponta a ponta | "pontas" = furo vertical em cada ponta
furo_corda      = "longitudinal"; // [nenhum, longitudinal, pontas]
diametro_furo   = 15;     // diâmetro do furo (mm) - considere a corda + ~1 mm de folga
chanfro_furo    = 1.2;   // chanfro nas bocas do furo (só no modo "pontas")
// formato gota no furo longitudinal: imprime deitado sem suporte
furo_gota       = false;

/* [Qualidade] */
degraus_borda   = 12;    // fatias usadas no arredondamento
$fn             = 96;

// ---------- cálculos ----------
dx = comprimento/2 - raio_lobo;          // centro dos lobos no eixo X
dy = raio_lobo * afastamento_lobo;       // centro dos lobos no eixo Y
comp_util = 2*dx - 2*raio_lobo*0.9;      // trecho livre da haste p/ o texto
n_letras  = max(len(nome), 1);
tam_auto  = min(largura_haste*0.62, comp_util / (n_letras*0.72*espacamento));
tam_txt   = tamanho_texto > 0 ? tamanho_texto : tam_auto;

// ---------- perfil 2D do osso ----------
module osso_2d() {
    // fechamento morfológico: arredonda as quinas côncavas
    offset(r = -raio_concordancia) offset(r = raio_concordancia)
    union() {
        square([2*dx, largura_haste], center = true);
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx*dx, sy*dy]) circle(r = raio_lobo);
    }
}

// ---------- corpo 3D com bordas arredondadas ----------
// Fatias empilhadas com recuo circular (perfil de quarto de círculo)
module corpo() {
    rb = min(raio_borda, espessura/2 - 0.01);
    h  = rb / degraus_borda;
    recuo = function(z) rb - sqrt(rb*rb - (rb - z)*(rb - z));

    // parte reta do meio
    translate([0, 0, rb])
        linear_extrude(espessura - 2*rb) osso_2d();

    // fatias de baixo e de cima
    for (i = [0 : degraus_borda - 1]) {
        z  = i*h;
        r_ = recuo(z + h/2);
        translate([0, 0, z])
            linear_extrude(h + 0.001) offset(delta = -r_) osso_2d();
        translate([0, 0, espessura - z - h])
            linear_extrude(h + 0.001) offset(delta = -r_) osso_2d();
    }
}

// ---------- texto ----------
module texto_2d() {
    text(nome, size = tam_txt, font = fonte, spacing = espacamento,
         halign = "center", valign = "center");
}

// ---------- furos para corda ----------
rf = diametro_furo / 2;

// seção do furo longitudinal (no plano YZ), opcionalmente em gota
module secao_furo() {
    if (furo_gota)
        hull() {
            circle(r = rf);
            // ponta da gota para cima (+Z) a 45°
            translate([0, rf*sqrt(2) - 0.01]) square(0.02, center = true);
        }
    else
        circle(r = rf);
}

module furos() {
    if (furo_corda == "longitudinal") {
        // eixo X, ponta da gota para +Z
        translate([0, 0, espessura/2])
            rotate([90, 0, 90])
                linear_extrude(comprimento + 10, center = true) secao_furo();
    }
    else if (furo_corda == "pontas") {
        for (sx = [-1, 1])
            translate([sx*dx, 0, 0]) {
                translate([0, 0, -1]) cylinder(r = rf, h = espessura + 2);
                // chanfros em cima e embaixo
                translate([0, 0, -0.01])
                    cylinder(r1 = rf + chanfro_furo, r2 = rf, h = chanfro_furo);
                translate([0, 0, espessura - chanfro_furo + 0.01])
                    cylinder(r1 = rf, r2 = rf + chanfro_furo, h = chanfro_furo);
            }
    }
}

// ---------- montagem ----------
difference() {
    if (modo_texto == "gravado") {
        difference() {
            corpo();
            translate([0, 0, espessura - altura_texto])
                linear_extrude(altura_texto + 1) texto_2d();
        }
    } else {
        union() {
            corpo();
            translate([0, 0, espessura - 0.01])
                linear_extrude(altura_texto + 0.01) texto_2d();
        }
    }
    furos();
}

// ---------- avisos ----------
echo(str("Tamanho do texto usado: ", tam_txt, " mm"));
if (furo_corda == "longitudinal") {
    topo_furo = espessura/2 + (furo_gota ? rf*sqrt(2) : rf);
    sobra = espessura - topo_furo - (modo_texto == "gravado" ? altura_texto : 0);
    echo(str("Parede entre o furo e o topo/texto: ", sobra, " mm"));
    if (sobra < 3)
        echo("AVISO: parede fina acima do furo - aumente a espessura ou reduza o diâmetro do furo");
}
