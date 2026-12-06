% TESTE_ETAPA1 Executa exclusivamente a parte de Ikhlas da Etapa 1.
% Altere apenas numero_grupo antes de executar no GNU Octave.

clear; clc;
numero_grupo = []; % Obrigatorio: por exemplo, 3.
if isempty(numero_grupo)
  error('Defina numero_grupo em teste_etapa1.m antes de executar.');
end
p = parametros(numero_grupo);

fprintf('Grupo %d | J = %.2f kg.m^2\n\n', p.numero_grupo, p.J);
fprintf('%5s %12s %16s %16s %16s\n', 'h', 'Metodo', 'omega(12)', ...
        'erro abs.', 'erro relativo (%)');
for h = p.passos
  [t, w_euler] = euler(p, h);
  [~, w_heun] = heun(p, h);
  [~, w_pm] = ponto_medio(p, h);
  w_exata = solucao_analitica(t, p);
  resultados = {'Euler', w_euler; 'Heun', w_heun; 'Ponto medio', w_pm};
  for i = 1:rows(resultados)
    w = resultados{i, 2};
    erro_abs = abs(w(end) - w_exata(end));
    erro_rel = 100 * erro_abs / abs(w_exata(end));
    fprintf('%5.1f %12s %16.8f %16.8e %16.8f\n', h, resultados{i,1}, ...
            w(end), erro_abs, erro_rel);
  end
  assert(max(abs(w_heun - w_pm)) < 1e-12, ...
         'Heun e ponto medio deveriam coincidir neste modelo.');
end
fprintf('\nTeste concluido: Heun e ponto medio coincidem ate a precisao numerica.\n');
