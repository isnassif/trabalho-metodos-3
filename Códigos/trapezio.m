function I = trapezio(t, y, modo)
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

  validar_pontos(t, y);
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

function validar_pontos(t, y)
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
