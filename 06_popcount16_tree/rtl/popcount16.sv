`default_nettype none

module popcount16(
  input logic [15:0] x,
  output logic [4:0] n  
  );
  
  logic [1:0] n1 [8];
  logic [2:0] n2 [4];
  logic [3:0] n3 [2];
  
  always_comb begin
    //premier niveau d'addition, 8 sommes de 1 bit (un bit + son voisin) 
    //ce qui donne un resultat sur 2 bits (valeurs posibles: 0,1 ou 2)
    for (int i = 0; i < 8; i++) begin
      n1[i] = x[2*i] + x[2*i+1];
    end
    
    //deuxieme niveau d'addition, 4 sommes de 2 bits  
    //ce qui donne un resultat sur 3 bits (valeurs posibles: de 0 à 7)
    for (int i = 0; i < 4; i++) begin
      n2[i] = n1[2*i] + n1[2*i+1];
    end
    
    //trosieme niveau d'addition, 2 sommes de 3 bits  
    //ce qui donne un resultat sur 4 bits (valeurs posibles: de 0 à 15)
    for (int i = 0; i < 2; i++) begin
      n3[i] = n2[2*i] + n2[2*i+1];
    end
  end
  
  //derneir niveau d'addition, 1 somme de 4 bits
  //ce qui donne un resultat sur 5 bits pour compter jusqu'à 16, le resultats max
  //(valeurs possibles de 0 à 31 sur 5 bits mais max count = 16 car taille de l'entrée)
  assign n = n3[0] + n3[1];

endmodule

`default_nettype wire