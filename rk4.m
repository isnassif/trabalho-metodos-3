function [t, w] = rk4(f, t0, tf, w0, h)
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
