clear; clc; 

%% EXC 2.2

load("covid_data_Sweden.mat") % contains x, start_date, n

% x = covid-19 cases reported per day
% n = days, i.e. length 690
% start_date = Feb-4-2020


% The data fluctuates quite a lot due to variations in 
% reporting on weekdays and weekends. The underlying 
% situation is therefore better described using a sliding 
% average over seven days.


%% a) seven day MA-filter

h = [1/7 1/7 1/7 1/7 1/7 1/7 1/7];

x2 = conv(x, h, "same");

figure; hold on; 
plot(x2,'r-')
plot(x,'b--')
hold off;
xlabel("Day");
ylabel("Reported COVID-19 cases");
title("COVID-19 cases - 7-day MA");
legend("7-day MA","Raw data");
grid on;

%% b) Linear precictor for next value with p-coeffs, p-lags

% Use the first 49 data points to estimate the coefficients

y = x2; clear("x2")
N = 49;
P = 1:48;

PRESS = zeros(length(P),1);

% Autocorrelation sequence
r = xcorr(y(1:N), 'biased');

% non-negative lags
r = r(N:end);
r = r(:);



for p = P

    % autocorrelation matrix
    R = toeplitz(r(1:p));

    r_vec = r(2:p+1);

    % coefficients
    a = R \ r_vec;
    a = a(:);

    

    % day 50 to 690
    y_pred = zeros(length(y)-N,1);

    for k = N+1:length(y)
        temp = a(:).' * y(k-1:-1:k-p);
        y_pred(k-N) = temp;
    end
    
    
    % PRESS
    PRESS(p) = sum((y_pred - y(N+1:end)).^2);

end

% best model order
[best_PRESS,best_p] = min(PRESS);

fprintf('Best model order: %d\n', best_p);
fprintf('Lowest PRESS: %.2f\n', best_PRESS);

% Plot PRESS
figure;
plot(P,PRESS,'o-');
xlabel('Model order p');
ylabel('PRESS');
title('PRESS versus model order');
grid on;




%% c) Plot y[n], y_hat[n] and e[n] for best model

p = best_p;


R = toeplitz(r(1:p));
r_vec = r(2:p+1);


a = R \ r_vec;
a = a(:);

% 50 to 690
y_pred = zeros(length(y)-N,1);

for k = N+1:length(y)
    y_pred(k-N) = a.' * y(k-1:-1:k-p);
end

% error
e = y_pred - y(N+1:end);

% Plot
figure; grid on; hold on;
plot(N+1:length(y), y(N+1:end), 'b-', 'LineWidth', 1);
plot(N+1:length(y), y_pred, 'r--', 'LineWidth', 1);
plot(N+1:length(y), e, 'g-', 'LineWidth', 1);
xlabel('Day');
ylabel('COVID-19 cases');
title(sprintf('Best linear predictor, p = %d', best_p));
legend('y[n]', '\hat{y}[n]', 'e[n] = \hat{y}[n] - y[n]');
hold off;