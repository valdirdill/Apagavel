unit RaizQuadradaUtils;

interface

function RaizQuadrada(const Numero: Double): Double;

implementation

uses
  System.Math,
  System.SysUtils;

function RaizQuadrada(const Numero: Double): Double;
begin
  if Numero < 0 then
    raise EArgumentOutOfRangeException.Create('Nao e possivel calcular raiz quadrada de numero negativo.');

  Result := Sqrt(Numero);
end;

end.
