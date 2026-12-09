% Etapa 1 - Grupo 7, J = 4 + 0,5*7 = 7,5 kg.m^2
% Requer na mesma pasta: euler.m, heun.m, ponto_medio.m (do colega), rk3.m, rk4.m
% Adaptadores compatibilizam as interfaces dos integrantes.
clear; clc; close all;
pasta_projeto = fileparts(mfilename('fullpath'));
addpath(pasta_projeto);
addpath(fullfile(pasta_projeto, 'Códigos'));
p = parametros(7);
tau = 6.0; b = 1.2; J = 7.5; t0 = 0; tf = 12; w0 = 0;
f    = @(t,w) tau/J - (b/J)*w;
wexa = @(t) (tau/b)*(1 - exp(-(b/J)*t));
erro = @(num) abs(num - wexa(tf))/wexa(tf)*100;

passos = [2 0.5];
nomes  = {'Euler','Heun','Ponto Medio','RK3','RK4'};
fun = {@(f,t0,tf,w0,h) euler(p,h), @(f,t0,tf,w0,h) heun(p,h), ...
       @(f,t0,tf,w0,h) ponto_medio(p,h), @rk3, @rk4};
W2 = cell(1,5);

for k = 1:2
  h = passos(k);
  fprintf('\n--- h = %.1f s ---\n', h);
  fprintf('%-12s %-14s %-12s\n','Metodo','w(12)','Erro rel (%)');
  for m = 1:5
    [t, w] = fun{m}(f, t0, tf, w0, h);
    fprintf('%-12s %-14.8f %-12.6f\n', nomes{m}, w(end), erro(w(end)));
    if h == 2, W2{m} = w; T2 = t; end
    if m == 5   % pontos do RK4 para a Etapa 2
      if h == 2, t_rk4_h2 = t; w_rk4_h2 = w;
      else       t_rk4_h05 = t; w_rk4_h05 = w; end
    end
  end
end
save('pontos_rk4.mat','t_rk4_h2','w_rk4_h2','t_rk4_h05','w_rk4_h05');

% Grafico h = 2 s vs solucao analitica
tt = linspace(t0, tf, 400);
figure; hold on; grid on;
plot(tt, wexa(tt), 'k-', 'LineWidth', 2);
mk = {'o--','s--','^--','d--','x--'};
for m = 1:5
  plot(T2, W2{m}, mk{m}, 'LineWidth', 1.2);
end
legend([{'Analitica'}, nomes], 'Location','southeast');
xlabel('t (s)'); ylabel('\omega(t) (rad/s)');
title('Velocidade angular, h = 2 s (Grupo 7, J = 7,5 kg.m^2)');
print('grafico_etapa1.png','-dpng');
