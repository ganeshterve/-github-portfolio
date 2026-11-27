clear all
% Muhammad Hamza
%Ganesh Vasant Terve

Lx = 120; 
Ly =100;
Nx= 40; 
Ny = 30;
Doil = 10e-7;
x = linspace(0, Lx, Nx); 
y = linspace(0, Ly, Ny); 
dx = 1/(Nx-1)*Lx; 
dy = 1/(Ny-1)*Ly;
dt = 10;
t=0;
t_end =500; 


ux = ones(Nx,Ny)*1;
uy = ones(Nx,Ny)*0.5*sin(0.1*t);

S= zeros(Nx,Ny);
for i = 1:Nx
    for j = 1:Ny
        dist = sqrt((x(i) - 30)^2 + (y(j) - 75)^2);
        if dist <= 10
            S(i,j) = 0.05;
        end
    end
end


zeroGradient = 0;
fixedValue = 1;
Yoil.values =zeros(Nx,Ny) ;
Yoil.boundary_top = zeroGradient;
Yoil.boundary_right = zeroGradient;
Yoil.boundary_left = fixedValue;
Yoil.boundary_bottom = zeroGradient;
Yoil.boundary_left_values = ones(Ny,1)*0;



while t < t_end
    t = t + dt;
    uy = ones(Nx,Ny)*0.5*sin(0.1*t);
    Ab = ddt(Yoil, dt) + div(Yoil, ux, uy, dx, dy) - laplacian(Yoil, Doil, dx, dy) - source(S);
    Ab = apply_boundaries(Ab, Yoil);
    Yoil = solve(Ab, Yoil);
    plot2D(x, y, t, Yoil);
end


function Ab = laplacian( Yoil,Doil, dx,dy)
    [Nx,Ny] = size(Yoil.values);
    Ab = zeros(Nx*Ny, Nx*Ny+1);
    for i = 2:Nx-1
        for j = 2:Ny-1
            p = (j-1)*Nx+i;
            Ab(p,p-1) = Doil/dx^2;
            Ab(p,p) = -2*Doil/dx^2-2*Doil/dy^2;
            Ab(p,p+1) = Doil/dx^2;
            Ab(p,p-Nx) = Doil/dy^2;
            Ab(p,p+Nx) = Doil/dy^2;
        end
    end
end


function Ab = ddt(Yoil, dt)
    [Nx,Ny] = size(Yoil.values);
    Ab = zeros(Nx*Ny, Nx*Ny+1);
    for i = 2:Nx-1
        for j = 2:Ny-1
            p = (j-1)*Nx+i;
            Ab(p,p) = 1/dt ;
            Ab(p, Nx*Ny+1) =Yoil.values(i,j)/dt;
        end
    end
end 


function Yoil = solve(Ab,Yoil)
    [Nx, Ny] = size(Yoil.values); 
    A = Ab(1:Nx*Ny,1:Nx*Ny);
    b = Ab(1:Nx*Ny, Nx*Ny+1);
    Yoil_new = A\b;
    Yoil.values = reshape(Yoil_new, [Nx,Ny]);
end

function Ab = apply_boundaries(Ab, Yoil)
    zeroGradient = 0;
    [Nx,Ny] = size(Yoil.values);
    j = 1;
    for i = 1:Nx 
        p = (j-1)*Nx + i;
        Ab(p, 1:Nx*Ny+1) = 0; 
        if Yoil.boundary_bottom == zeroGradient
            Ab(p,p) = 1;
            Ab(p,p+Nx) = -1; 
        else 
            Ab(p,p) = 1;
            Ab(p, Nx*Ny+1) = Yoil.boundary_bottom_values(i); % right-hand side b
        end 
    end
    j = Ny; 
    for i = 1:Nx 
        p = (j-1)*Nx + i;
        Ab(p, 1:Nx*Ny+1) = 0; 
        if Yoil.boundary_top == zeroGradient
            Ab(p,p) = 1;
            Ab(p,p-Nx) = -1; 
        else 
            Ab(p,p) = 1;
            Ab(p, Nx*Ny+1) = Yoil.boundary_top_values(i);
        end  
    end
    
    i = 1;
    for j = 1:Ny 
        p = (j-1)*Nx + i;
        Ab(p, 1:Nx*Ny+1) = 0; 
        if Yoil.boundary_left == zeroGradient
            Ab(p,p) = 1;
            Ab(p,p+1) = -1; 
        else 
            Ab(p,p) = 1;
            Ab(p, Nx*Ny+1) = Yoil.boundary_left_values(j); 
        end 
    end
    i = Nx;
    for j = 1:Ny 
        p = (j-1)*Nx + i;
        Ab(p, 1:Nx*Ny+1) = 0; 
        if Yoil.boundary_right == zeroGradient
            Ab(p,p) = 1;
            Ab(p,p-1) = -1; 
        else 
            Ab(p,p) = 1;
            Ab(p, Nx*Ny+1) = Yoil.boundary_right_values(j); 
        end 
    end
   
end



function plot2D(x,y,t,Yoil)
    clf;
    imagesc(x,y,transpose(Yoil.values));
    set(gca,'YDir','normal');
    colormap(jet(256));
    c = colorbar();
    c.Label.String= 'Yoil';
    xlabel("x (m)");
    ylabel("y (m)");
    title(['t = ' num2str(t) ' s']);
    pause(0.001);
end


function Ab = div(Yoil,ux,uy,dx,dy) 
    [Nx,Ny] = size(Yoil.values);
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

function Ab = source(S)
    [Nx,Ny] = size(S);
    Ab = zeros(Nx*Ny,Nx*Ny+1);
    for i = 2:Nx-1
        for j = 2:Ny-1
             p = (j-1)*Nx+i;
             Ab(p,Nx*Ny+1) = -S(i,j);
        end
    end
end