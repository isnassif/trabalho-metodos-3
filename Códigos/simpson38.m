function I = simpson38(t, y, modo)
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

  validar_pontos(t, y);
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

function validar_pontos(t, y)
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
