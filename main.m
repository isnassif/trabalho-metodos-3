% MAIN - Integracao das Etapas 1 e 2. Lucas Guerra, Grupo 7.
% Execute main na pasta do projeto. Para entregar um unico arquivo, use
% motor_cc_final.m, que contem tambem as implementacoes dos integrantes.
% Os resultados sao gravados em resultados/, ao lado deste arquivo.
clear; clc;
pasta_projeto = fileparts(mfilename('fullpath'));
addpath(pasta_projeto);
addpath(fullfile(pasta_projeto, 'Códigos'));

% Parametros centralizados: J = 4 + 0.5 * numero_grupo.
numero_grupo = 7;
p = parametros(numero_grupo);
f = @(t, w) (p.tau - p.b * w) / p.J;
nomes = {'Euler', 'Heun', 'Ponto Medio', 'RK3', 'RK4'};
% Adaptadores preservam as interfaces originais dos integrantes.
metodos = {@(h) euler(p, h), @(h) heun(p, h), ...
           @(h) ponto_medio(p, h), ...
           @(h) rk3(f, p.t0, p.tf, p.omega0, h), ...
           @(h) rk4(f, p.t0, p.tf, p.omega0, h)};
pasta_saida = fullfile(pasta_projeto, 'resultados');
if ~exist(pasta_saida, 'dir'), mkdir(pasta_saida); end

omega_exata = solucao_analitica(p.tf, p);
theta_exata = integral_analitica(p);
fprintf('Grupo %d | J = %.2f kg.m^2\n', numero_grupo, p.J);
fprintf('omega(12) exata = %.10f rad/s\n', omega_exata);
fprintf('theta exata     = %.10f rad\n\n', theta_exata);

% ETAPA 1: duas malhas, cinco metodos e erro no instante final.
% Colunas numericas: h, omega(12), erro absoluto, erro relativo (%).
tabela_etapa1 = zeros(10, 4);
malhas = cell(1, 2);
curvas_grosseiras = cell(1, 5);
fprintf('ETAPA 1\n%-13s %5s %16s %16s\n', ...
        'Metodo', 'h (s)', 'omega(12)', 'Erro rel. (%)');
fid = fopen(fullfile(pasta_saida, 'tabela_etapa1.csv'), 'w');
if fid < 0, error('Nao foi possivel criar tabela_etapa1.csv.'); end
fprintf(fid, 'metodo,h_s,omega_12_rad_s,erro_absoluto_rad_s,erro_relativo_percentual\n');
for k = 1:numel(p.passos)
  h = p.passos(k);
  for m = 1:numel(metodos)
    [t, w] = metodos{m}(h);
    assert(numel(t) == round((p.tf-p.t0)/h)+1);
    assert(all(isfinite(w)) && abs(t(end)-p.tf) < 1e-12);
    erro_abs = abs(w(end) - omega_exata);
    erro_rel = 100 * erro_abs / abs(omega_exata);
    linha = (k-1)*numel(metodos) + m;
    tabela_etapa1(linha, :) = [h, w(end), erro_abs, erro_rel];
    fprintf('%-13s %5.1f %16.10f %16.10f\n', nomes{m}, h, w(end), erro_rel);
    fprintf(fid, '%s,%.1f,%.15g,%.15g,%.15g\n', nomes{m}, h, w(end), erro_abs, erro_rel);
    if k == 1, curvas_grosseiras{m} = w; end
    if m == 5, malhas{k} = struct('h', h, 't', t, 'w', w); end
  end
end
fclose(fid);

% Exporta todos os pontos RK4. A Etapa 2 usa somente estes vetores,
% sem avaliar a solucao analitica dentro das regras de quadratura.
t_rk4_h2 = malhas{1}.t; w_rk4_h2 = malhas{1}.w;
t_rk4_h05 = malhas{2}.t; w_rk4_h05 = malhas{2}.w;
save(fullfile(pasta_saida, 'pontos_rk4.mat'), ...
     't_rk4_h2', 'w_rk4_h2', 't_rk4_h05', 'w_rk4_h05');
arquivos_rk4 = {'pontos_rk4_h2.csv', 'pontos_rk4_h05.csv'};
for k = 1:2
  fid = fopen(fullfile(pasta_saida, arquivos_rk4{k}), 'w');
  if fid < 0, error('Nao foi possivel criar o CSV de pontos RK4.'); end
  fprintf(fid, 't_s,omega_rad_s\n');
  fprintf(fid, '%.15g,%.15g\n', [malhas{k}.t; malhas{k}.w]);
  fclose(fid);
end

% ETAPA 2: regras simples apenas na malha h=2; compostas nas duas.
regras = {'Trapezio Simples', 'Simpson 1/3 Simples', ...
          'Simpson 3/8 Simples', 'Trapezio Composto', ...
          'Simpson 1/3 Composto', 'Simpson 3/8 Composto'};
integradores = {@trapezio, @simpson13, @simpson38, ...
               @trapezio, @simpson13, @simpson38};
modos = {'simples', 'simples', 'simples', ...
         'composto', 'composto', 'composto'};
% Colunas: h da malha RK4, subintervalos da malha RK4, pontos usados,
% theta numerico, erro absoluto e erro relativo (%).
tabela_etapa2 = zeros(9, 6);
nomes_etapa2 = cell(9, 1);
fprintf('\nETAPA 2 | integral exata = %.10f rad\n', theta_exata);
fprintf('%-22s %5s %7s %16s %16s\n', ...
        'Regra', 'h RK4', 'Pontos', 'theta (rad)', 'Erro rel. (%)');
fid = fopen(fullfile(pasta_saida, 'tabela_etapa2.csv'), 'w');
if fid < 0, error('Nao foi possivel criar tabela_etapa2.csv.'); end
fprintf(fid, 'regra,h_rk4_s,n_malha_rk4,pontos_usados,theta_rad,erro_absoluto_rad,erro_relativo_percentual\n');
linha = 0;
for k = 1:2
  t = malhas{k}.t; w = malhas{k}.w;
  n = numel(t)-1;
  if k == 1, indices = 1:6; else, indices = 4:6; end
  for r = indices
    theta = integradores{r}(t, w, modos{r});
    if r <= 3, pontos_usados = r+1; else, pontos_usados = n+1; end
    erro_abs = abs(theta-theta_exata);
    erro_rel = 100 * erro_abs / abs(theta_exata);
    linha = linha+1;
    nomes_etapa2{linha} = regras{r};
    tabela_etapa2(linha, :) = [malhas{k}.h, n, pontos_usados, theta, erro_abs, erro_rel];
    fprintf('%-22s %5.1f %7d %16.10f %16.10f\n', ...
            regras{r}, malhas{k}.h, pontos_usados, theta, erro_rel);
    fprintf(fid, '%s,%.1f,%d,%d,%.15g,%.15g,%.15g\n', ...
            regras{r}, malhas{k}.h, n, pontos_usados, theta, erro_abs, erro_rel);
  end
end
fclose(fid);
save(fullfile(pasta_saida, 'resultados_completos.mat'), 'p', 'nomes', ...
     'omega_exata', 'theta_exata', 'tabela_etapa1', 'tabela_etapa2', ...
     'nomes_etapa2', 'malhas', 'curvas_grosseiras');

% Grafico solicitado pelo professor: h=2 s frente a curva analitica.
tt = linspace(p.t0, p.tf, 400);
figura = figure('Name', 'Motor CC - Etapa 1', 'Color', 'w');
plot(tt, solucao_analitica(tt, p), 'k-', 'LineWidth', 2);
hold on; grid on;
estilos = {'o--', 's--', '^--', 'd--', 'x--'};
for m = 1:5
  plot(t_rk4_h2, curvas_grosseiras{m}, estilos{m}, 'LineWidth', 1.2);
end
xlabel('Tempo (s)'); ylabel('Velocidade angular (rad/s)');
title(sprintf('Motor CC - Grupo %d | J = %.2f kg.m^2 | h = 2 s', numero_grupo, p.J));
legend([{'Analitica'}, nomes], 'Location', 'southeast');
print(figura, fullfile(pasta_saida, 'grafico_etapa1.png'), '-dpng', '-r200');
fprintf('\nExecucao concluida. Arquivos gerados em: %s\n', pasta_saida);
