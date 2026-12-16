
clear; clc;
load("lab3_data.mat")

%% Exercise 2.3 - Blind Deconvolution

x = x_diesel(:);

% Sample freq
fs = fs_diesel;

% samples
N = length(x);

% Filter length
M = 401;

% Step size
mu = 0.0002; 


iterations = 2000;




f = zeros(M,1);


f(round(M/2)) = 1;


K = zeros(iterations,1);

%% Blind deconvolution

for k = 1:iterations

    % output from filter
    y = filter(f, 1, x);

    % Mean square value
    my2 = mean(y.^2);

    % Kurtosis
    kurt = mean(y.^4) / (my2^2);

    K(k) = kurt;

    % Cross correlations unbiased
    Rxy3 = xcorr(x, y.^3, 'unbiased');
    Rxy = xcorr(x, y, 'unbiased');

    % Extract relevant M corr vals
    center = N;

    Rxy3 = Rxy3(center:center+M-1);
    Rxy = Rxy(center:center+M-1);

    % Gradient
    gradient = (1/my2^2)*Rxy3 - ...
               (kurt/my2)*Rxy;

    % Update filter coefficients
    f = f + mu*gradient;

end

%% Final output

y = filter(f, 1, x);

% Final kurtosis
my2 = mean(y.^2);
K_final = mean(y.^4)/(my2^2);

disp('Final kurtosis:');
disp(K_final);

%% Plot original and deconvolved signal

figure;

subplot(2,1,1);
plot(x);
title('Original diesel signal');
xlabel('Samples');
ylabel('Amplitude');
grid on;

subplot(2,1,2);
plot(y);
title('Deconvolved diesel signal');
xlabel('Samples');
ylabel('Amplitude');
grid on;

%% Plot kurtosis evolution

figure;
plot(K);
title('Kurtosis evolution');
xlabel('Iteration');
ylabel('Kurtosis');
grid on;

%% Frequency response of deconvolution filter

figure;
freqz(f, 1, 2048, fs);
title('Frequency response of deconvolution filter');

%% Listen to original and deconvolved signals

disp('Playing original signal...');
soundsc(x, fs);
pause(length(x)/fs + 1);

disp('Playing deconvolved signal...');
soundsc(y, fs);



