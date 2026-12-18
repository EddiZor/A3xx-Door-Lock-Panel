// --- PARAMETRI CONFIGURABILI ---

// Dimensioni della piastrina
lunghezza = 14.3;            // Dimensione asse X in mm
larghezza = 14.3;            // Dimensione asse Y in mm
spessore_totale = 3.0;       // Spessore totale asse Z in mm
raggio_arrotondamento = 1.5; // Raggio di curvatura degli angoli in mm

// Fessura di separazione centrale (paraluce interno)
fessura_spessore = 1.5;      // Larghezza scanalatura (asse Y) in mm
fessura_altezza  = 2.5;      // Altezza scanalatura dal basso (asse Z) in mm
fessura_lunghezza = lunghezza + 2; 

// Testi scambiati di posizione
testo_superiore = "OPEN";    // Riga in alto (+Y)
testo_inferiore = "FAULT";   // Riga in basso (-Y)
dimensione_font = 2.6;       // Dimensione del font in mm

// Parametri del tratto
ispessimento_tratto  = 0.18; // Espansione del tratto delle lettere
spaziatura_caratteri = 1.08; // Spaziatura tra i caratteri

// Ponticelli di supporto stencil (antiradice per le isole)
larghezza_ponte = 0.6;       // Spessore del ponte di giunzione (0.5 - 0.7 mm)

// Posizioni stimate X dei ponticelli per il font di default
pos_x_O = -3.1;              // Centro della "O" in OPEN
pos_x_P = -0.9;              // Centro della "P" in OPEN
pos_x_A = -2.1;              // Centro della "A" in FAULT

// Distanza delle scritte dal centro Y
distanza_y = larghezza / 4; 

$fn = 60; // Risoluzione delle curvature

// --- MODULI DEI PONTICELLI (2D) ---

// Ponticelli per le lettere "O" e "P" in OPEN (ora in alto, a +distanza_y)
module ponticelli_open() {
    // Taglio verticale che spezza la O sopra e sotto mantenendo il centro unito
    translate([pos_x_O, distanza_y])
        square([larghezza_ponte, 2.8], center = true);
    
    // Taglio orizzontale sul fianco destro della pancia della P
    translate([pos_x_P + 0.65, distanza_y + 0.5])
        square([1.2, larghezza_ponte], center = true);
}

// Ponticello per la lettera "A" in FAULT (ora in basso, a -distanza_y)
module ponticelli_fault() {
    // Collega la cuspide superiore della A verso l'alto
    translate([pos_x_A, -distanza_y + 0.6])
        square([larghezza_ponte, 1.2], center = true);
}

// --- GENERAZIONE MODELLO ---
difference() {
    // 1. Corpo principale con angoli arrotondati
    linear_extrude(height = spessore_totale)
        offset(r = raggio_arrotondamento)
        square([lunghezza - 2 * raggio_arrotondamento, larghezza - 2 * raggio_arrotondamento], center = true);

    // 2. Fessura di separazione centrale (sale dal basso fino a 2.5 mm)
    translate([-fessura_lunghezza / 2, -fessura_spessore / 2, -0.05])
        cube([fessura_lunghezza, fessura_spessore, fessura_altezza + 0.05]);

    // 3. Scavo dei testi passanti da Z = -1 a Z = spessore + 1
    translate([0, 0, -1])
        linear_extrude(height = spessore_totale + 2) {
            
            // Riga superiore: OPEN (con ponti su O e P)
            difference() {
                translate([0, distanza_y, 0])
                    offset(r = ispessimento_tratto)
                    text(testo_superiore, 
                         size = dimensione_font, 
                         spacing = spaziatura_caratteri,
                         halign = "center", 
                         valign = "center", 
                         font = "Liberation Sans:style=Bold");
                
                ponticelli_open();
            }
            
            // Riga inferiore: FAULT (con ponte sulla A)
            difference() {
                translate([0, -distanza_y, 0])
                    offset(r = ispessimento_tratto)
                    text(testo_inferiore, 
                         size = dimensione_font, 
                         spacing = spaziatura_caratteri,
                         halign = "center", 
                         valign = "center", 
                         font = "Liberation Sans:style=Bold");
                
                ponticelli_fault();
            }
        }
}