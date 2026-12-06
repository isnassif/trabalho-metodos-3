function [t, omega] = ponto_medio(p, h)
% PONTO_MEDIO Integra a dinamica do motor CC pelo metodo do ponto medio.
%   Neste problema f(omega) = (tau - b*omega)/J e uma funcao afim.

  validar_entrada(p, h);
  t = p.t0:h:p.tf;
  omega = zeros(size(t));
  omega(1) = p.omega0;
  for k = 1:numel(t)-1
    k1 = (p.tau - p.b * omega(k)) / p.J;
    omega_meio = omega(k) + (h/2) * k1;
    k_meio = (p.tau - p.b * omega_meio) / p.J;
    omega(k+1) = omega(k) + h * k_meio;
  end
end

function validar_entrada(p, h)
  if h <= 0 || abs((p.tf-p.t0)/h - round((p.tf-p.t0)/h)) > 1e-12
    error('h deve ser positivo e dividir exatamente o intervalo [t0, tf].');
  end
end
