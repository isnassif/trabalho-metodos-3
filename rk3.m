function [t, w] = rk3(f, t0, tf, w0, h)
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
