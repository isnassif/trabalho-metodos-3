% TESTE_ETAPA2 Executa exclusivamente a parte de Felipe Amorim da Etapa 2.
% Numero do grupo confirmado: 7 (J = 7.50 kg.m^2).
% Aplica todas as regras de integracao numerica exclusivamente sobre os pontos
% discretos (t_i, omega_i) gerados pelo metodo RK4 nas malhas h = 2 s (n = 6)
% e h = 0.5 s (n = 24), comparando com a integral analitica exata.

clear; clc;
numero_grupo = 7;
p = parametros(numero_grupo);

% Obtencao dos pontos discretos via RK4 (usa rk4.m quando disponivel no repositorio;
% caso contrario, executa o RK4 classico localmente para manter este teste autonomo)
usar_rk4_externo = (exist('rk4', 'file') == 2);
malhas = cell(1, numel(p.passos));

for m = 1:numel(p.passos)
  h = p.passos(m);
  if usar_rk4_externo
    f = @(t, w) (p.tau - p.b * w) / p.J;
    [t, w] = rk4(f, p.t0, p.tf, p.omega0, h);
  else
    t = p.t0:h:p.tf;
    w = zeros(size(t));
    w(1) = p.omega0;
    for k = 1:(numel(t) - 1)
      k1 = (p.tau - p.b * w(k)) / p.J;
      k2 = (p.tau - p.b * (w(k) + (h / 2) * k1)) / p.J;
      k3 = (p.tau - p.b * (w(k) + (h / 2) * k2)) / p.J;
      k4 = (p.tau - p.b * (w(k) + h * k3)) / p.J;
      w(k + 1) = w(k) + (h / 6) * (k1 + 2 * k2 + 2 * k3 + k4);
    end
  end
  malhas{m} = struct('h', h, 't', t, 'w', w);
end

t_h2  = malhas{1}.t;  w_h2  = malhas{1}.w;
t_h05 = malhas{2}.t;  w_h05 = malhas{2}.w;

% Valor exato da integral analitica em [0, 12]
theta_exata = integral_analitica(p);

% Aplicacao das 9 combinacoes exigidas na Etapa 2
resultados = {
  'h = 2 s (n = 6)',    'Trapezio Simples',     trapezio(t_h2, w_h2, 'simples');
  'h = 2 s (n = 6)',    'Simpson 1/3 Simples',  simpson13(t_h2, w_h2, 'simples');
  'h = 2 s (n = 6)',    'Simpson 3/8 Simples',  simpson38(t_h2, w_h2, 'simples');
  'h = 2 s (n = 6)',    'Trapezio Composto',    trapezio(t_h2, w_h2, 'composto');
  'h = 2 s (n = 6)',    'Simpson 1/3 Composto', simpson13(t_h2, w_h2, 'composto');
  'h = 2 s (n = 6)',    'Simpson 3/8 Composto', simpson38(t_h2, w_h2, 'composto');
  'h = 0.5 s (n = 24)', 'Trapezio Composto',    trapezio(t_h05, w_h05, 'composto');
  'h = 0.5 s (n = 24)', 'Simpson 1/3 Composto', simpson13(t_h05, w_h05, 'composto');
  'h = 0.5 s (n = 24)', 'Simpson 3/8 Composto', simpson38(t_h05, w_h05, 'composto')
};

fprintf('Grupo %d | J = %.2f kg.m^2\n', p.numero_grupo, p.J);
fprintf('Integral analitica exata: theta = %.8f rad\n\n', theta_exata);
fprintf('%-20s %-22s %14s %15s %14s\n', ...
        'Malha', 'Regra de Integracao', 'theta (rad)', 'Erro abs.', 'Erro rel. (%)');
fprintf('%s\n', repmat('-', 1, 89));

for i = 1:size(resultados, 1)
  malha = resultados{i, 1};
  regra = resultados{i, 2};
  theta_num = resultados{i, 3};
  erro_abs = abs(theta_num - theta_exata);
  erro_rel = 100 * erro_abs / abs(theta_exata);
  fprintf('%-20s %-22s %14.8f %15.8e %14.8f\n', ...
          malha, regra, theta_num, erro_abs, erro_rel);
end

% Verificacoes de consistencia (exatidao polinomial e comparacao da Questao 3)
t_verif = 0:1:6;
assert(abs(trapezio(t_verif, 2 * t_verif + 3, 'composto') - 54) < 1e-12, ...
       'Trapezio deve ser exato para polinomios de grau <= 1.');
assert(abs(simpson13(t_verif, t_verif.^3, 'composto') - 324) < 1e-12, ...
       'Simpson 1/3 deve ser exato para polinomios de grau <= 3.');
assert(abs(simpson38(t_verif, t_verif.^3, 'composto') - 324) < 1e-12, ...
       'Simpson 3/8 deve ser exato para polinomios de grau <= 3.');

erro_simp13_n6 = abs(resultados{5, 3} - theta_exata);
erro_trap_n24  = abs(resultados{7, 3} - theta_exata);
assert(erro_simp13_n6 < erro_trap_n24, ...
       'Simpson 1/3 Composto (n=6) deveria superar Trapezio Composto (n=24).');

fprintf('\nTeste concluido com sucesso: todas as verificacoes passaram.\n');
