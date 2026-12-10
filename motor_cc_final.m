% MOTOR_CC_FINAL - Arquivo unico de entrega. Integracao: Lucas Guerra.
% Grupo 7 | J = 7.5 kg.m^2. Execute motor_cc_final no GNU Octave.
% Implementacoes dos integrantes incorporadas, sem dependencias de outros .m.
% Relatorio e Etapa 3: resultados/Relatorio_Motor_CC_Grupo_7.pdf.
% Funcao principal executavel no GNU Octave.
function motor_cc_final()

% EXECUCAO INTEGRADA DAS ETAPAS 1 E 2
clear; clc;
pasta_projeto = fileparts(mfilename('fullpath'));

% Parametros centralizados: J = 4 + 0.5 * numero_grupo.
numero_grupo = 7;
p = mc_parametros(numero_grupo);
f = @(t, w) (p.tau - p.b * w) / p.J;
nomes = {'Euler', 'Heun', 'Ponto Medio', 'RK3', 'RK4'};
% Adaptadores preservam as interfaces originais dos integrantes.
metodos = {@(h) mc_euler(p, h), @(h) mc_heun(p, h), ...
           @(h) mc_ponto_medio(p, h), ...
           @(h) mc_rk3(f, p.t0, p.tf, p.omega0, h), ...
           @(h) mc_rk4(f, p.t0, p.tf, p.omega0, h)};
pasta_saida = fullfile(pasta_projeto, 'resultados');
if ~exist(pasta_saida, 'dir'), mkdir(pasta_saida); end

omega_exata = mc_solucao_analitica(p.tf, p);
theta_exata = mc_integral_analitica(p);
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
integradores = {@mc_trapezio, @mc_simpson13, @mc_simpson38, ...
               @mc_trapezio, @mc_simpson13, @mc_simpson38};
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
plot(tt, mc_solucao_analitica(tt, p), 'k-', 'LineWidth', 2);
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

end

% Implementacao incorporada de parametros.m
function p = mc_parametros(numero_grupo)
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

% Implementacao incorporada de solucao_analitica.m
function omega = mc_solucao_analitica(t, p)
% SOLUCAO_ANALITICA Solucao exata de J*domega/dt + b*omega = tau.
  if ~isstruct(p) || ~all(isfield(p, {'tau', 'b', 'J', 'omega0'}))
    error('p deve ser a estrutura retornada por parametros.');
  end
  if p.J <= 0 || p.b <= 0, error('J e b devem ser positivos.'); end
  omega_eq = p.tau / p.b;
  omega = omega_eq + (p.omega0 - omega_eq) .* exp(-(p.b / p.J) .* t);
end

% Implementacao incorporada de euler.m
function [t, omega] = mc_euler(p, h)
% EULER Integra a dinamica do motor CC pelo metodo de Euler explicito.
  mc_euler_validar_entrada(p, h); t = p.t0:h:p.tf;
  omega = zeros(size(t)); omega(1) = p.omega0;
  for k = 1:numel(t)-1
    f = (p.tau - p.b * omega(k)) / p.J;
    omega(k+1) = omega(k) + h * f;
  end
end
function mc_euler_validar_entrada(p, h)
  if h <= 0 || abs((p.tf-p.t0)/h - round((p.tf-p.t0)/h)) > 1e-12
    error('h deve ser positivo e dividir exatamente o intervalo [t0, tf].');
  end
end

% Implementacao incorporada de heun.m
function [t, omega] = mc_heun(p, h)
% HEUN Integra a dinamica do motor CC pelo metodo de Heun (RK2).
  mc_heun_validar_entrada(p, h); t = p.t0:h:p.tf;
  omega = zeros(size(t)); omega(1) = p.omega0;
  for k = 1:numel(t)-1
    k1 = (p.tau - p.b * omega(k)) / p.J;
    omega_predita = omega(k) + h * k1;
    k2 = (p.tau - p.b * omega_predita) / p.J;
    omega(k+1) = omega(k) + h * (k1 + k2) / 2;
  end
end
function mc_heun_validar_entrada(p, h)
  if h <= 0 || abs((p.tf-p.t0)/h - round((p.tf-p.t0)/h)) > 1e-12
    error('h deve ser positivo e dividir exatamente o intervalo [t0, tf].');
  end
end

% Implementacao incorporada de ponto_medio.m
function [t, omega] = mc_ponto_medio(p, h)
% PONTO_MEDIO Integra a dinamica do motor CC pelo metodo do ponto medio.
  mc_ponto_medio_validar_entrada(p, h); t = p.t0:h:p.tf;
  omega = zeros(size(t)); omega(1) = p.omega0;
  for k = 1:numel(t)-1
    k1 = (p.tau - p.b * omega(k)) / p.J;
    omega_meio = omega(k) + (h/2) * k1;
    k_meio = (p.tau - p.b * omega_meio) / p.J;
    omega(k+1) = omega(k) + h * k_meio;
  end
end
function mc_ponto_medio_validar_entrada(p, h)
  if h <= 0 || abs((p.tf-p.t0)/h - round((p.tf-p.t0)/h)) > 1e-12
    error('h deve ser positivo e dividir exatamente o intervalo [t0, tf].');
  end
end

% Implementacao incorporada de rk3.m
function [t, w] = mc_rk3(f, t0, tf, w0, h)
  % Runge-Kutta de 3a ordem (Kutta): coeficientes 1/6, 4/6, 1/6
  t = t0:h:tf;
  n = length(t);
  w = zeros(1, n);
  w(1) = w0;
  for i = 1:n-1
    k1 = f(t(i), w(i));
    k2 = f(t(i) + h/2, w(i) + (h/2)*k1);
    k3 = f(t(i) + h,   w(i) - h*k1 + 2*h*k2);
    w(i+1) = w(i) + (h/6)*(k1 + 4*k2 + k3);
  end
end

% Implementacao incorporada de rk4.m
function [t, w] = mc_rk4(f, t0, tf, w0, h)
  % Runge-Kutta de 4a ordem classico
  t = t0:h:tf;
  n = length(t);
  w = zeros(1, n);
  w(1) = w0;
  for i = 1:n-1
    k1 = f(t(i), w(i));
    k2 = f(t(i) + h/2, w(i) + (h/2)*k1);
    k3 = f(t(i) + h/2, w(i) + (h/2)*k2);
    k4 = f(t(i) + h,   w(i) + h*k3);
    w(i+1) = w(i) + (h/6)*(k1 + 2*k2 + 2*k3 + k4);
  end
end

% Implementacao incorporada de integral_analitica.m
function theta = mc_integral_analitica(p, t0, tf)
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

% Implementacao incorporada de trapezio.m
function I = mc_trapezio(t, y, modo)
% TRAPEZIO Calcula a integral numerica pelas regras do Trapezio Simples e Composto.
%   I = TRAPEZIO(t, y) aplica o Trapezio Simples se houver 2 pontos ou o
%   Trapezio Composto se houver mais de 2 pontos.
%   I = TRAPEZIO(t, y, 'simples') utiliza apenas os extremos t(1) e t(end):
%     I = (t(end) - t(1)) * (y(1) + y(end)) / 2
%   I = TRAPEZIO(t, y, 'composto') aplica a regra composta sobre todos os
%   n = numel(t) - 1 subintervalos de passo uniforme h:
%     I = (h / 2) * (y(1) + 2 * sum(y(2:end-1)) + y(end))
%
%   Implementacao manual (sem uso de trapz, quad ou integral).

  mc_trapezio_validar_pontos(t, y);
  t = t(:);
  y = y(:);
  n = numel(t) - 1;

  if nargin < 3 || isempty(modo)
    if n == 1
      modo = 'simples';
    else
      modo = 'composto';
    end
  end

  if ~ischar(modo)
    error('modo deve ser ''simples'' ou ''composto''.');
  end

  switch lower(modo)
    case 'simples'
      % Utiliza exclusivamente os extremos do intervalo [t(1), t(end)]
      I = (t(end) - t(1)) * (y(1) + y(end)) / 2;

    case 'composto'
      % Verifica malha igualmente espacada
      h = t(2) - t(1);
      if n > 1 && max(abs(diff(t) - h)) > 1e-10
        error('O Trapezio Composto requer malha com passo uniforme h.');
      end

      % Soma dos pontos internos com peso 2
      soma_interna = 0;
      for i = 2:n
        soma_interna = soma_interna + y(i);
      end
      I = (h / 2) * (y(1) + 2 * soma_interna + y(end));

    otherwise
      error('Modo invalido. Use ''simples'' ou ''composto''.');
  end
end

function mc_trapezio_validar_pontos(t, y)
  if nargin < 2 || ~isnumeric(t) || ~isnumeric(y) || ~isvector(t) || ~isvector(y)
    error('t e y devem ser vetores numericos.');
  end
  if numel(t) ~= numel(y) || numel(t) < 2
    error('t e y devem ter o mesmo tamanho e pelo menos 2 pontos.');
  end
  if any(~isfinite(t)) || any(~isfinite(y))
    error('t e y devem conter apenas valores finitos.');
  end
  if any(diff(t(:)) <= 0)
    error('t deve estar em ordem estritamente crescente.');
  end
end

% Implementacao incorporada de simpson13.m
function I = mc_simpson13(t, y, modo)
% SIMPSON13 Calcula a integral numerica pelas regras de Simpson 1/3 Simples e Composto.
%   I = SIMPSON13(t, y) aplica Simpson 1/3 Simples se houver 3 pontos (n = 2)
%   ou Simpson 1/3 Composto se houver mais de 3 pontos com n par.
%   I = SIMPSON13(t, y, 'simples') utiliza tres pontos igualmente espacados:
%   t(1), ponto medio t(1 + n/2) e t(end):
%     I = (h_simples / 3) * (y(1) + 4 * y(meio) + y(end))
%   I = SIMPSON13(t, y, 'composto') aplica a regra composta sobre todos os
%   n = numel(t) - 1 subintervalos (com n par e passo uniforme h):
%     I = (h / 3) * (y0 + 4*(y1 + y3 + ... + y_{n-1}) + 2*(y2 + y4 + ... + y_{n-2}) + yn)
%
%   Implementacao manual (sem uso de trapz, quad ou integral).

  mc_simpson13_validar_pontos(t, y);
  t = t(:);
  y = y(:);
  n = numel(t) - 1;

  if mod(n, 2) ~= 0
    error('Simpson 1/3 requer numero par de subintervalos (n = numel(t) - 1).');
  end

  h = t(2) - t(1);
  if max(abs(diff(t) - h)) > 1e-10
    error('Simpson 1/3 requer malha com passo uniforme h.');
  end

  if nargin < 3 || isempty(modo)
    if n == 2
      modo = 'simples';
    else
      modo = 'composto';
    end
  end

  if ~ischar(modo)
    error('modo deve ser ''simples'' ou ''composto''.');
  end

  switch lower(modo)
    case 'simples'
      % Seleciona os pontos t0, t_meio e tf (ex.: t = 0, 6 e 12 para n = 6)
      idx_meio = 1 + n / 2;
      h_simples = (t(end) - t(1)) / 2;
      I = (h_simples / 3) * (y(1) + 4 * y(idx_meio) + y(end));

    case 'composto'
      % Em indexacao 1-based do Octave:
      %   y(2), y(4), ..., y(n)   correspondem a y1, y3, ..., y_{n-1} (peso 4)
      %   y(3), y(5), ..., y(n-1) correspondem a y2, y4, ..., y_{n-2} (peso 2)
      soma_peso4 = 0;
      for i = 2:2:n
        soma_peso4 = soma_peso4 + y(i);
      end

      soma_peso2 = 0;
      for i = 3:2:(n - 1)
        soma_peso2 = soma_peso2 + y(i);
      end

      I = (h / 3) * (y(1) + 4 * soma_peso4 + 2 * soma_peso2 + y(end));

    otherwise
      error('Modo invalido. Use ''simples'' ou ''composto''.');
  end
end

function mc_simpson13_validar_pontos(t, y)
  if nargin < 2 || ~isnumeric(t) || ~isnumeric(y) || ~isvector(t) || ~isvector(y)
    error('t e y devem ser vetores numericos.');
  end
  if numel(t) ~= numel(y) || numel(t) < 3
    error('t e y devem ter o mesmo tamanho e pelo menos 3 pontos.');
  end
  if any(~isfinite(t)) || any(~isfinite(y))
    error('t e y devem conter apenas valores finitos.');
  end
  if any(diff(t(:)) <= 0)
    error('t deve estar em ordem estritamente crescente.');
  end
end

% Implementacao incorporada de simpson38.m
function I = mc_simpson38(t, y, modo)
% SIMPSON38 Calcula a integral numerica pelas regras de Simpson 3/8 Simples e Composto.
%   I = SIMPSON38(t, y) aplica Simpson 3/8 Simples se houver 4 pontos (n = 3)
%   ou Simpson 3/8 Composto se houver mais de 4 pontos com n multiplo de 3.
%   I = SIMPSON38(t, y, 'simples') utiliza quatro pontos igualmente espacados
%   ao longo do intervalo [t(1), t(end)] (ex.: t = 0, 4, 8 e 12 para n = 6):
%     I = (3 * h_simples / 8) * (y(i1) + 3*y(i2) + 3*y(i3) + y(i4))
%   I = SIMPSON38(t, y, 'composto') divide o intervalo em blocos consecutivos
%   de 3 subintervalos (n multiplo de 3, passo uniforme h):
%     I = sum_{blocos} (3 * h / 8) * (y(k) + 3*y(k+1) + 3*y(k+2) + y(k+3))
%
%   Implementacao manual (sem uso de trapz, quad ou integral).

  mc_simpson38_validar_pontos(t, y);
  t = t(:);
  y = y(:);
  n = numel(t) - 1;

  if mod(n, 3) ~= 0
    error('Simpson 3/8 requer numero de subintervalos multiplo de 3 (n = numel(t) - 1).');
  end

  h = t(2) - t(1);
  if max(abs(diff(t) - h)) > 1e-10
    error('Simpson 3/8 requer malha com passo uniforme h.');
  end

  if nargin < 3 || isempty(modo)
    if n == 3
      modo = 'simples';
    else
      modo = 'composto';
    end
  end

  if ~ischar(modo)
    error('modo deve ser ''simples'' ou ''composto''.');
  end

  switch lower(modo)
    case 'simples'
      % Seleciona 4 pontos igualmente espacados em [t(1), t(end)]
      passo = n / 3;
      i1 = 1;
      i2 = 1 + passo;
      i3 = 1 + 2 * passo;
      i4 = n + 1;
      h_simples = (t(end) - t(1)) / 3;
      I = (3 * h_simples / 8) * (y(i1) + 3 * y(i2) + 3 * y(i3) + y(i4));

    case 'composto'
      % Aplica a regra 3/8 em blocos consecutivos de 3 subintervalos
      I = 0;
      for k = 1:3:n
        I = I + (3 * h / 8) * (y(k) + 3 * y(k + 1) + 3 * y(k + 2) + y(k + 3));
      end

    otherwise
      error('Modo invalido. Use ''simples'' ou ''composto''.');
  end
end

function mc_simpson38_validar_pontos(t, y)
  if nargin < 2 || ~isnumeric(t) || ~isnumeric(y) || ~isvector(t) || ~isvector(y)
    error('t e y devem ser vetores numericos.');
  end
  if numel(t) ~= numel(y) || numel(t) < 4
    error('t e y devem ter o mesmo tamanho e pelo menos 4 pontos.');
  end
  if any(~isfinite(t)) || any(~isfinite(y))
    error('t e y devem conter apenas valores finitos.');
  end
  if any(diff(t(:)) <= 0)
    error('t deve estar em ordem estritamente crescente.');
  end
end
