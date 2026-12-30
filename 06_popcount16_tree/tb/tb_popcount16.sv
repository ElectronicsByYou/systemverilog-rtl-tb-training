`default_nettype none
`timescale 1ns/1ps

module tb_popcount16;
  //entrées/sorties
  logic [15:0] x;
  logic [4:0] n;
  
  
  //valeurs attendues par le modele de reference pour comparaison avec le rtl
  logic [4:0] expected_n;
  
  //nombres de checks et d'erreurs:
  int checks;
  int errors;
  
  //DUT
  popcount16 dut (
    .x(x),
    .n(n)
    );
  
  function automatic logic [4:0] popcount16_model (
    input logic [15:0] v
  );
  return 5'($countones(v));
  endfunction
  
  task automatic check();
    
    #1;
    expected_n = popcount16_model(x);
    checks++;
    
    //cas d'erreur
    if ( n !== expected_n) begin
      $error(" [FAIL] : for x = 0x %h , expected n = %d  but got n = %d", x, expected_n, n);
      errors++;
    end
  endtask
  
  initial begin
    checks = 0;
    errors = 0;
    
    for (int i = 0; i < 2**16; i++)begin
      x = 16'(i);
      check();
    end
    
    if (checks !== 2**16 || errors !== 0) begin
      $display (" [ERROR] : got %d errors on %d checks", errors, checks);
    end else begin
      $display (" [PASS] : got 0 errors on %d checks", checks);
    end
    
    $finish;
  end
    
endmodule

`default_nettype wire