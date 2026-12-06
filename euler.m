function [t, omega] = euler(p, h)
% EULER Integra a dinamica do motor CC pelo metodo de Euler explicito.
%   [t, omega] = EULER(p, h), com h dividindo o intervalo [t0, tf].

  validar_entrada(p, h);
  t = p.t0:h:p.tf;
  omega = zeros(size(t));
  omega(1) = p.omega0;
  for k = 1:numel(t)-1
    f = (p.tau - p.b * omega(k)) / p.J;
    omega(k+1) = omega(k) + h * f;
  end
end

function validar_entrada(p, h)
  if h <= 0 || abs((p.tf-p.t0)/h - round((p.tf-p.t0)/h)) > 1e-12
    error('h deve ser positivo e dividir exatamente o intervalo [t0, tf].');
  end
end
