clear; clc; 

load("lab3_data.mat")

%% Exercise 2.2 

% samples
N = length(x);

% Filter order
M = 3;

% Forgetting factor
lambda = 1;

% cov matrix
delta = 1000;
P = delta * eye(M);


w = zeros(M,1);

W = zeros(M,N);

% error
e = zeros(N,1);

% RLS 
for n = M+1:N

    
    u = x(n-1:-1:n-M);

    
    x_hat = w' * u + d(n);

    % error
    e(n) = x(n) - x_hat;

    % Kalman gain
    k = (P*u) / (lambda + u'*P*u);

    % Update coeff
    w = w + k * e(n);

    % Update cov - matrix
    P = (P - k*u'*P) / lambda;
    
    
    
    W(:,n) = w;
    
end

% coefficients
disp('RLS coeff:');
disp(w);



%% Plot coefficient evolution

figure;

subplot(3,1,1);
plot(W(1,:));
title('Evolution of RLS coefficient w1');
xlabel('Number of samples');
ylabel('w1');
grid on;

subplot(3,1,2);
plot(W(2,:));
title('Evolution of RLS coefficient w2');
xlabel('Number of samples');
ylabel('w2');
grid on;

subplot(3,1,3);
plot(W(3,:));
title('Evolution of RLS coefficient w3');
xlabel('Number of samples');
ylabel('w3');
grid on;


%% Plot estimation error

figure;

plot(e);
title('RLS estimation error');
xlabel('Number of samples');
ylabel('Error');
grid on;
