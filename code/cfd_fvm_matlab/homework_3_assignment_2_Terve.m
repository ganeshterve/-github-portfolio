clear all
% Muhammad Hamza
%Ganesh Vasant Terve 

Lx = 1; 
Ly =1;
Nx= 30; 
Ny = 30;
alpha = 0 ;
%alpha = 5e-4;
x = linspace(0, Lx, Nx); 
y = linspace(0, Ly, Ny); 
dx = 1/(Nx-1)*Lx; 
dy = 1/(Ny-1)*Ly;
dt = 2;
t=0;
t_end =200; 
ux = ones(Nx,Ny)*0.01;
uy = zeros(Nx,Ny);

zeroGradient = 0;
fixedValue = 1;

T.values =zeros(Nx,Ny) ;
T.boundary_top = fixedValue;
T.boundary_right = zeroGradient;
T.boundary_left = fixedValue;
T.boundary_bottom = fixedValue;
T.boundary_top_values = ones(Nx,1)*1;
T.boundary_bottom_values = ones(Nx,1)*0;
T.boundary_left_values = ones(Ny,1)*0;

for j = 1:Ny
    if y(j) >= Ly/2
        T.boundary_left_values(j) = 1;
    end
end


while t < t_end
    t = t + dt;
    Ab = ddt(T, dt) + div(T, ux, uy, dx, dy) - laplacian(T, alpha, dx, dy);
    Ab = apply_boundaries(Ab, T);
    T = solve(Ab, T);
    plot2D(x, y, t, T); 
end


function Ab = laplacian( T,alpha, dx,dy)
    [Nx,Ny] = size(T.values);
    Ab = zeros(Nx*Ny, Nx*Ny+1);
    for i = 2:Nx-1
        for j = 2:Ny-1
            p = (j-1)*Nx+i;
            Ab(p,p-1) = alpha/dx^2;
            Ab(p,p) = -2*alpha/dx^2-2*alpha/dy^2;
            Ab(p,p+1) = alpha/dx^2;
            Ab(p,p-Nx) = alpha/dy^2;
            Ab(p,p+Nx) = alpha/dy^2;
        end
    end
end


function Ab = ddt(T, dt)
    [Nx,Ny] = size(T.values);
    Ab = zeros(Nx*Ny, Nx*Ny+1);
    for i = 2:Nx-1
        for j = 2:Ny-1
            p = (j-1)*Nx+i;
            Ab(p,p) = 1/dt ;
            Ab(p, Nx*Ny+1) =T.values(i,j)/dt;
        end
    end
end 


function T = solve(Ab,T)
    [Nx, Ny] = size(T.values); 
    A = Ab(1:Nx*Ny,1:Nx*Ny);
    b = Ab(1:Nx*Ny, Nx*Ny+1);
    % solve the system of equations. The result are the temperature
    % at each location at n+1, but as a (NxNy)x1 vector
    Tnew = A\b;
    % convert the temperature values back into a Nx x Ny matrix
    T.values = reshape(Tnew, [Nx,Ny]);
end

function Ab = apply_boundaries(Ab, T)
    zeroGradient = 0;
    [Nx,Ny] = size(T.values);
    j = 1;
    for i = 1:Nx 
        p = (j-1)*Nx + i;
        Ab(p, 1:Nx*Ny+1) = 0; 
        if T.boundary_bottom == zeroGradient
            Ab(p,p) = 1;
            Ab(p,p+Nx) = -1; 
        else % fixed value
            Ab(p,p) = 1;
            Ab(p, Nx*Ny+1) = T.boundary_bottom_values(i); % right-hand side b
        end 
    end
    j = Ny; 
    for i = 1:Nx 
        p = (j-1)*Nx + i;
        Ab(p, 1:Nx*Ny+1) = 0; 
        if T.boundary_top == zeroGradient
            Ab(p,p) = 1;
            Ab(p,p-Nx) = -1; 
        else 
            Ab(p,p) = 1;
            Ab(p, Nx*Ny+1) = T.boundary_top_values(i);
        end  
    end
    
    i = 1;
    for j = 1:Ny 
        p = (j-1)*Nx + i;
        Ab(p, 1:Nx*Ny+1) = 0; 
        if T.boundary_left == zeroGradient
            Ab(p,p) = 1;
            Ab(p,p+1) = -1; 
        else 
            Ab(p,p) = 1;
            Ab(p, Nx*Ny+1) = T.boundary_left_values(j); 
        end 
    end
    i = Nx;
    for j = 1:Ny 
        p = (j-1)*Nx + i;
        Ab(p, 1:Nx*Ny+1) = 0; 
        if T.boundary_right == zeroGradient
            Ab(p,p) = 1;
            Ab(p,p-1) = -1; 
        else 
            Ab(p,p) = 1;
            Ab(p, Nx*Ny+1) = T.boundary_right_values(j); 
        end 
    end
   
end



function plot2D(x,y,t,T)
    clf;
    imagesc(x,y,transpose(T.values));
    set(gca,'YDir','normal');
    colormap(jet(256));
    c = colorbar();
    c.Label.String= 'Temperature (-)';
    
    xlabel("x (m)");
    ylabel("y (m)");
    title(['t = ' num2str(t) ' s']);
    pause(0.001);
end


function Ab = div(T,ux,uy,dx,dy)
    [Nx,Ny] = size(T.values);
    Ab = zeros(Nx*Ny, Nx*Ny+1);
    for i = 2:Nx-1
        for j = 2:Ny-1
            p = (j-1)*Nx + i;
            if ux(i,j) < 0
                Ab(p,p) = Ab(p,p) - ux(i,j)/dx;
                Ab(p,p+1) = ux(i,j)/dx;
            else
                Ab(p,p) = Ab(p,p) + ux(i,j)/dx;
                Ab(p,p-1) = -ux(i,j)/dx;
            end
            if uy(i,j) < 0
                Ab(p,p) = Ab(p,p) - uy(i,j)/dy;
                Ab(p,p+Nx) = uy(i,j)/dy;
            else
                Ab(p,p) = Ab(p,p) + uy(i,j)/dy;
                Ab(p,p-Nx) = -uy(i,j)/dy;
            end
        end
    end
 
end