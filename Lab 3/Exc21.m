clear; clc;
load("lab3_data.mat")

% d  = insignal, drivande signal till Ar(3)-processen, N(0,1)
% x = output of AR(3) process, courpted by additative Gauss noise
% x_diesel = recording of diesel engine
% fs_diesel = sample frequency for x_diesel



%% Illustrate data
figure;

subplot(2,1,1);
plot(x);
title('Signal x');
xlabel('Samples');
ylabel('Amplitude');
grid on;

subplot(2,1,2);
plot(d);
title('Desired signal d');
xlabel('Samples');
ylabel('Amplitude');
grid on;





% AR(3) coefficient estimation

% samples
N = length(x);

% Filter order
M = 3;

% Step size
%mu = 0.0001;
mu = 0.00008;

w = zeros(M,1);

W = zeros(M,N);

% error
e = zeros(N,1);

% LMS algorithm
for n = M+1:N

    
    u = x(n-1:-1:n-M);

    
    x_hat = w' * u + d(n);

    % error
    e(n) = x(n) - x_hat;

    
    w = w + mu * e(n) * u;
    W(:,n) = w;

end

% Final coefficients
disp('Final LMS coefficients:');
disp(w);




figure;

subplot(3,1,1);
plot(W(1,:));
title('Evolution of coefficient w1');
xlabel('Number of samples');
ylabel('w1');
grid on;

subplot(3,1,2);
plot(W(2,:));
title('Evolution of coefficient w2');
xlabel('Number of samples');
ylabel('w2');
grid on;

subplot(3,1,3);
plot(W(3,:));
title('Evolution of coefficient w3');
xlabel('Number of samples');
ylabel('w3');
grid on;

