clc; clear; close all;

% =========================================================
% REGULADOR DE VOLTAJE - METODO DE RUNGE-KUTTA 4
% 6 graficas de estados + 2 graficas de salida
% =========================================================

A = [ 0         0          0         -46.32;
      62.5    -62.5        0           0;
      5.84112 -5.83262   -0.0934579    0;
      0         0         40         -40 ];

B = [46.32; 0; 0; 0];
C = [0 0 1 0];
D = 0;

t0 = 0; tf = 10;
x0 = [0;0;0;0];
h  = [0.1 0.01 0.001];

estilosEstados = {'r-','b-','g-','m-'};
estilosSalida  = {'r-','b--','g-.'};

for tipo = 1:2

    if tipo == 1
        u = @(t) 1;
        nombreEntrada = 'Escalon unitario';
    else
        u = @(t) double(t < 5);
        nombreEntrada = 'Pulso rectangular de 5 s';
    end

    f = @(t,x) A*x + B*u(t);

    fprintf('\n   RUNGE-KUTTA 4 - REGULADOR DE VOLTAJE (%s)\n', nombreEntrada);
    fprintf('------------------------------------------------------------------------------------\n');
    fprintf('%8s %15s %15s %15s %15s %15s\n', ...
        'h','x1(tf)','x2(tf)','x3(tf)','x4(tf)','y(tf)');
    fprintf('------------------------------------------------------------------------------------\n');

    figSalida = figure('Name',['Salida - ' nombreEntrada], 'NumberTitle','off');
    hold on; grid on;
    leyendaSalida = cell(1,length(h)+1);

    for j = 1:length(h)

        hi = h(j);
        N  = round((tf - t0)/hi);

        t = zeros(1,N+1);
        x = zeros(4,N+1);
        y = zeros(1,N+1);
        uu = zeros(1,N+1);

        t(1)   = t0;
        x(:,1) = x0;
        uu(1)  = u(t(1));
        y(1)   = C*x(:,1) + D*uu(1);

        for i = 1:N
            k1 = f(t(i), x(:,i));
            k2 = f(t(i) + hi/2, x(:,i) + (hi/2)*k1);
            k3 = f(t(i) + hi/2, x(:,i) + (hi/2)*k2);
            k4 = f(t(i) + hi,   x(:,i) + hi*k3);

            x(:,i+1) = x(:,i) + (hi/6)*(k1 + 2*k2 + 2*k3 + k4);
            t(i+1)   = t(i) + hi;
            uu(i+1)  = u(t(i+1));
            y(i+1)   = C*x(:,i+1) + D*uu(i+1);
        end

        fprintf('%8.4f %15.6f %15.6f %15.6f %15.6f %15.6f\n', ...
            hi, x(1,end), x(2,end), x(3,end), x(4,end), y(end));

        figure('Name',['Estados - ' nombreEntrada ' - h=' num2str(hi)], ...
               'NumberTitle','off');
        hold on; grid on;
        plot(t, x(1,:), estilosEstados{1}, 'LineWidth', 1.5);
        plot(t, x(2,:), estilosEstados{2}, 'LineWidth', 1.5);
        plot(t, x(3,:), estilosEstados{3}, 'LineWidth', 1.5);
        plot(t, x(4,:), estilosEstados{4}, 'LineWidth', 1.5);
        xlabel('Tiempo [s]');
        ylabel('Estados');
        title(['Runge-Kutta 4 - ' nombreEntrada ' - h = ' num2str(hi)]);
        legend('x_1(t)','x_2(t)','x_3(t)','x_4(t)','Location','best');
        hold off;

        figure(figSalida);
        plot(t, y, estilosSalida{j}, 'LineWidth', 2);
        leyendaSalida{j+1} = ['y(t), h = ' num2str(hi)];

        if j == length(h)
            tEntrada = t;
            uEntrada = uu;
        end
    end

    figure(figSalida);
    plot(tEntrada, uEntrada, 'k:', 'LineWidth', 2.2);
    xlabel('Tiempo [s]');
    ylabel('Salida');
    title(['Salida del sistema - Runge-Kutta 4 - ' nombreEntrada]);
    leyendaSalida{1} = 'u(t)';
    legend(leyendaSalida, 'Location','best');
    hold off;

    fprintf('------------------------------------------------------------------------------------\n');
end