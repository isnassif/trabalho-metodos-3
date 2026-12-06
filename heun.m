function [t, omega] = heun(p, h)
% HEUN Integra a dinamica do motor CC pelo metodo de Heun (RK2).
%   Usa a media entre a inclinacao inicial e a inclinacao prevista por Euler.

  validar_entrada(p, h);
  t = p.t0:h:p.tf;
  omega = zeros(size(t));
  omega(1) = p.omega0;
  for k = 1:numel(t)-1
    k1 = (p.tau - p.b * omega(k)) / p.J;
    omega_predita = omega(k) + h * k1;
    k2 = (p.tau - p.b * omega_predita) / p.J;
    omega(k+1) = omega(k) + h * (k1 + k2) / 2;
  end
end

function validar_entrada(p, h)
  if h <= 0 || abs((p.tf-p.t0)/h - round((p.tf-p.t0)/h)) > 1e-12
    error('h deve ser positivo e dividir exatamente o intervalo [t0, tf].');
  end
end
