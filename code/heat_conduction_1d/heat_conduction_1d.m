
Lx = 1; % m, length of the plate
Nx= 30; % number of points
T_left= 400; % K, left boundary
T_right= 300; % K, right boundary
% Nxmany x coordinates from 0 to Lx

x = linspace(0,Lx,Nx);
dx = 1/(Nx-1)*Lx; % m
dt = 20; % s, time step

sigma = 0.2; % m
mu = 0.5 ;% m
T_init = 350 + 100/(2*pi*sigma) * exp(-((x - mu).^2) / (2*sigma^2)); % K, initial condition

Told = T_init;
Told(1) = T_left; % overwrite the first element with the left boundary
Told(Nx) = T_right; % overwrite the last element with the right boundary
alpha = 1e-5*(Told/350).^5; % m2/s, thermal diffusivity
t = 0;
t_end = 50000;
T_analytical = 400*(1 - 0.822021484375*x).^(1/6);

while t < t_end
    t = t + dt;
    for i = 2:Nx-1
        Tnew(i) = Told(i) + dt*(((alpha(i+1)+alpha(i))*(Told(i+1)-Told(i)))+((alpha(i)+alpha(i-1))*(Told(i-1)-Told(i))))/(2*dx^2);
    end
    Tnew(1) = T_left;
    Tnew(Nx) = T_right;
    Told = Tnew;
    alpha = 1e-5*(Told/350).^5;
    clf;
    plot(x,Tnew,'-r','LineWidth',3);
    xlabel('x (m)');
    ylabel('T (K)');
    text(0.1,340,['t = ' num2str(t) ' s']);
    hold on; % add another line
    % plot the analytic solution
    plot(x,T_analytical,'--b','LineWidth',3);
    legend(["simulation", "exact solution"]);
    pause(0.01);
end

