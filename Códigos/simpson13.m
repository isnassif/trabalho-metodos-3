function I = simpson13(t, y, modo)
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

  validar_pontos(t, y);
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

function validar_pontos(t, y)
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
