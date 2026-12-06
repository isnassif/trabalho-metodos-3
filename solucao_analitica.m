function omega = solucao_analitica(t, p)
% SOLUCAO_ANALITICA Solucao exata de J*domega/dt + b*omega = tau.
%   Aceita t escalar ou vetor e uma estrutura p gerada por parametros.

  if ~isstruct(p) || ~all(isfield(p, {'tau', 'b', 'J', 'omega0'}))
    error('p deve ser a estrutura retornada por parametros.');
  end
  if p.J <= 0 || p.b <= 0
    error('J e b devem ser positivos.');
  end

  omega_eq = p.tau / p.b;
  omega = omega_eq + (p.omega0 - omega_eq) .* exp(-(p.b / p.J) .* t);
end
