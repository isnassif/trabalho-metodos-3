function p = parametros(numero_grupo)
% PARAMETROS Define os dados do modelo do motor CC.
%   p = PARAMETROS(numero_grupo) exige explicitamente o numero do grupo,
%   pois J = 4 + 0.5*numero_grupo. Nenhum valor e presumido.

  if nargin ~= 1 || ~isscalar(numero_grupo) || ~isnumeric(numero_grupo) || ...
     ~isfinite(numero_grupo) || numero_grupo < 0 || numero_grupo ~= fix(numero_grupo)
    error('Informe numero_grupo como um inteiro nao negativo.');
  end

  p.numero_grupo = numero_grupo;
  p.tau = 6; p.b = 1.2; p.J = 4 + 0.5*numero_grupo;
  p.omega0 = 0; p.t0 = 0; p.tf = 12; p.passos = [2, 0.5];
end
