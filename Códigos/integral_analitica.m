function theta = integral_analitica(p, t0, tf)
% INTEGRAL_ANALITICA Calcula a integral analitica exata de omega(t) em [t0, tf].
%   theta = INTEGRAL_ANALITICA(p) calcula o deslocamento angular exato
%   no intervalo [p.t0, p.tf] definido na estrutura retornada por parametros.
%   theta = INTEGRAL_ANALITICA(p, t0, tf) permite informar limites proprios.
%
%   A partir da solucao analitica da EDO do motor CC:
%     omega(t) = omega_eq + (omega0 - omega_eq) * exp(-(b/J) * t)
%   com omega_eq = tau / b, a primitiva exata resulta em:
%     theta = omega_eq * (tf - t0) ...
%             - (J / b) * (omega0 - omega_eq) * (exp(-(b/J)*tf) - exp(-(b/J)*t0))

  if nargin < 1 || ~isstruct(p) || ...
     ~all(isfield(p, {'tau', 'b', 'J', 'omega0', 't0', 'tf'}))
    error('p deve ser a estrutura retornada por parametros.');
  end
  if p.J <= 0 || p.b <= 0
    error('J e b devem ser positivos.');
  end

  if nargin < 2
    t0 = p.t0;
  end
  if nargin < 3
    tf = p.tf;
  end
  if ~isscalar(t0) || ~isscalar(tf) || ~isnumeric(t0) || ~isnumeric(tf) || tf < t0
    error('t0 e tf devem ser escalares numericos com tf >= t0.');
  end

  omega_eq = p.tau / p.b;
  taxa = p.b / p.J;

  theta = omega_eq * (tf - t0) ...
        - (p.J / p.b) * (p.omega0 - omega_eq) * (exp(-taxa * tf) - exp(-taxa * t0));
end
