% Muhammad Hamza
%Ganesh Vasant Terve
clear all



Lx = 0.1; 
Ly =0.1;
Nx= 50; 
Ny = 50;
 

dx = Lx/Nx; 
dy = Ly/Ny;
x = linspace(0.5*dx, Lx-0.5*dx, Nx); 
y = linspace(0.5*dy, Ly-0.5*dy, Ny);

dt = 0.02;

t_end =1.8; 
t = 0;

zeroGradient = 0;
fixedValue = 1;



ux.values = 0*ones(Nx,Ny);
ux.boundary_right = zeroGradient;
ux.boundary_left = fixedValue;
ux.boundary_top = fixedValue;
ux.boundary_bottom = fixedValue;
ux.boundary_top_values = 0* ones(Nx,1);
ux.boundary_bottom_values = 0 * ones(Nx,1);
ux.boundary_left_values = 0*ones(Ny,1);




uy.values = 0*ones(Nx,Ny);
uy.boundary_right = zeroGradient;
uy.boundary_left = fixedValue;
uy.boundary_top = fixedValue;
uy.boundary_bottom = fixedValue;
uy.boundary_top_values = 0 * ones(Nx,1);
uy.boundary_bottom_values = 0 * ones(Nx,1);
uy.boundary_left_values = 0 * ones(Ny,1);



T.values = 0*ones(Nx,Ny);
T.boundary_top = fixedValue;    
T.boundary_right = zeroGradient;
T.boundary_left = fixedValue;
T.boundary_bottom = fixedValue;
T.boundary_top_values = 0*ones(Nx,1);
T.boundary_left_values = 0*ones(Ny,1);
T.boundary_bottom_values = 0*ones(Nx,1);


for j = 1:Ny
    if (y(j) >= 0.4*Ly && y(j) <= 0.6*Ly)
        ux.boundary_left_values(j) = 0.1;
        T.boundary_left_values(j) = 1;
    end
end







nu.values =  1e-11*ones(Nx,Ny);
nu.boundary_top = fixedValue;
nu.boundary_right = fixedValue;
nu.boundary_left = fixedValue;
nu.boundary_bottom = fixedValue;
nu.boundary_left_values =  1e-11*ones(Ny,1) ;
nu.boundary_right_values =  1e-11*ones(Ny,1) ;
nu.boundary_top_values =  1e-11 * ones(Nx,1);
nu.boundary_bottom_values =  1e-11 * ones(Nx,1);


alpha.values =  1e-11*ones(Nx,Ny);
alpha.boundary_top = fixedValue;
alpha.boundary_right = fixedValue;
alpha.boundary_left = fixedValue;
alpha.boundary_bottom = fixedValue;
alpha.boundary_left_values =  1e-11*ones(Ny,1) ;
alpha.boundary_right_values =  1e-11*ones(Ny,1) ;
alpha.boundary_top_values =  1e-11 * ones(Nx,1);
alpha.boundary_bottom_values =  1e-11 * ones(Nx,1);


p.values =  0*ones(Nx,Ny);
p.boundary_top = zeroGradient;
p.boundary_right = fixedValue;
p.boundary_left = zeroGradient;
p.boundary_bottom = zeroGradient;
p.boundary_right_values = 0*ones(Ny,1);




rAdV.values = zeros(Nx,Ny);
rAdV.boundary_top = zeroGradient;
rAdV.boundary_right = zeroGradient;
rAdV.boundary_left = zeroGradient;
rAdV.boundary_bottom = zeroGradient;

dz =1 ;
dV = dx*dy*dz;



while t < t_end
    t = t + dt;
    ux= set_boundaries(ux);
    uy= set_boundaries(uy);
    p = set_boundaries(p);
    T = set_boundaries(T);
    ux_old = ux; % make a copy of the velocities 
    uy_old = uy; 
    nOuterCorrectors = 1;
    while nOuterCorrectors < 2
        nOuterCorrectors = nOuterCorrectors + 1; 
        [dpdx, dpdy] = expl_grad(p, dx, dy);

        Ab_x = ddt(ux_old, dt, dx, dy) + div(ux, uy, ux, dx, dy)  -laplacian(nu, ux, dx, dy) ;
        Ab_y = ddt(uy_old, dt, dx, dy) + div(ux, uy, uy, dx, dy)  -laplacian(nu, uy, dx, dy) ;
        ux = solve(Ab_x+source(dpdx,dx,dy), ux);
        uy = solve(Ab_y+source(dpdy,dx,dy), uy);
        ux= set_boundaries(ux);
        uy= set_boundaries(uy);
        rAdV.values = reshape(dV./diag(Ab_x), [Nx,Ny]);
        rAdV= set_boundaries(rAdV);

        nCorrectors = 1;
        while nCorrectors < 2
            nCorrectors = nCorrectors + 1;
            HbyA_x = get_HbyA(Ab_x, ux);
            HbyA_y = get_HbyA(Ab_y, uy);
            divHbyA = expl_div(HbyA_x, HbyA_y, dx, dy);
            Ab_p = laplacian(rAdV, p, dx, dy) - source(divHbyA, dx, dy);
    
            p = solve(Ab_p, p);
            p = set_boundaries(p);

            [dpdx, dpdy] = expl_grad(p, dx, dy);
            ux.values = HbyA_x.values- dpdx .* rAdV.values;
            uy.values = HbyA_y.values- dpdy .* rAdV.values;
            ux= set_boundaries(ux);
            uy= set_boundaries(uy);
        end 
        
    end
    Ab_T = ddt(T, dt, dx, dy) + div(ux, uy, T, dx, dy)  -laplacian(alpha, T, dx, dy) ;
    T = solve(Ab_T, T);
    T = set_boundaries(T);
    plot2D(x, y, t, T);
    

end





function HbyA = get_HbyA(Ab, u)
    [Nx,Ny] = size(u.values);
    A = Ab(1:Nx*Ny,1:Nx*Ny);
    b = Ab(1:Nx*Ny,Nx*Ny+1);
    Ap = diag(diag(A));
    M = A - Ap;
    rA = 1.0./diag(A);
    HbyA = u;
    HbyA.values = reshape( rA.*(-M*u.values(:) + b), [Nx,Ny]);
    HbyA = set_boundaries(HbyA);
end


function div_v= expl_div(vx, vy, dx, dy) 
    dz= 1;
    dV= dx*dy*dz;
    [Nx,Ny] = size(vx.values);
    div_v= zeros(Nx,Ny); 
    for i= 1:Nx
        for j = 1:Ny
            if i== 1
                w = vx.boundary_left_values(j);
            else
                w = 0.5*(vx.values(i,j) + vx.values(i-1,j));
            end
            if i== Nx
                e = vx.boundary_right_values(j);
            else
                e = 0.5*(vx.values(i,j) + vx.values(i+1,j));
            end
            if j== 1
                s = vy.boundary_bottom_values(i);
            else
                s = 0.5*(vy.values(i,j) + vy.values(i,j-1));
            end
            if j== Ny
                n = vy.boundary_top_values(i);
            else
                n = 0.5*(vy.values(i,j) + vy.values(i,j+1));
            end
    
    div_v(i,j) = (-w*dy*dz + e*dy*dz - s*dx*dz + n*dx*dz)/dV;
        end
    end
end






function T = set_boundaries(T)
    zeroGradient = 0;
    [Nx,Ny] = size(T.values);
    if T.boundary_top == zeroGradient
        T.boundary_top_values = T.values(1:Nx,Ny);
    end
    if T.boundary_bottom == zeroGradient
        T.boundary_bottom_values = T.values(1:Nx,1);
    end
    if T.boundary_right == zeroGradient
        T.boundary_right_values = T.values(Nx,1:Ny);
    end
    if T.boundary_left == zeroGradient
        T.boundary_left_values = T.values(1,1:Ny);
    end
   
end

function Ab = source(S,dx,dy)
    [Nx,Ny] = size(S);
    dz = 1;
    Ab = spalloc(Nx*Ny, Nx*Ny+1, 6*Nx*Ny);
    for i = 1:Nx
        for j = 1:Ny
             p = (j-1)*Nx+i;
             Ab(p,Nx*Ny+1) = -S(i,j)*dx*dy*dz;
        end
    end
end


function [dpdx,dpdy] = expl_grad(p, dx, dy)
    dz = 1;
    dV = dx*dy*dz;
    [Nx,Ny] = size(p.values);
    dpdx = zeros(Nx,Ny);
    dpdy = zeros(Nx,Ny);
    for i = 1:Nx
        for j = 1:Ny
            if i == 1
                pw = p.boundary_left_values(j);
            else
                pw = 0.5*(p.values(i,j) + p.values(i-1,j));
            end
            if i == Nx
                pe = p.boundary_right_values(j);
            else
                pe = 0.5*(p.values(i,j) + p.values(i+1,j));
            end
            if j == 1
                ps = p.boundary_bottom_values(i);
            else
                ps = 0.5*(p.values(i,j) + p.values(i,j-1));
            end
            if j == Ny
                pn = p.boundary_top_values(i);
            else
                pn = 0.5*(p.values(i,j) + p.values(i,j+1));
            end
    
            dpdx(i,j) = (-pw*dy*dz + pe*dy*dz)/dV;
            dpdy(i,j) = (-ps*dx*dz + pn*dx*dz)/dV;
        end
    end
end

function Ab = div(ux, uy, T, dx, dy)

    dz = 1;
    zeroGradient = 0;
    fixedValue = 1;
    [Nx, Ny] = size(T.values);
    Ab = spalloc(Nx*Ny, Nx*Ny+1, 6*Nx*Ny);

    for i = 1:Nx
        for j = 1:Ny
    
            p = (j-1)*Nx + i;
    
            if i == 1
    
                uxw = ux.boundary_left_values(j);
    
                if T.boundary_left == zeroGradient
    
                    Ab(p,p) = Ab(p,p) - uxw*dy*dz;
    
                else
    
                    Ab(p,Nx*Ny+1) = Ab(p,Nx*Ny+1) + ...
                        uxw*T.boundary_left_values(j)*dy*dz;
    
                end
    
            else
    
                uxw = 0.5*(ux.values(i,j) + ux.values(i-1,j));
    
                if uxw >= 0
    
                    Ab(p,p-1) = Ab(p,p-1) - uxw*dy*dz;
    
                else
    
                    Ab(p,p) = Ab(p,p) - uxw*dy*dz;
    
                end
    
            end
    
            if i == Nx
    
                uxe = ux.boundary_right_values(j);
    
                if T.boundary_right == zeroGradient
    
                    Ab(p,p) = Ab(p,p) + uxe*dy*dz;
    
                else
    
                    Ab(p,Nx*Ny+1) = Ab(p,Nx*Ny+1) - ...
                        uxe*T.boundary_right_values(j)*dy*dz;
    
                end
    
            else
    
                uxe = 0.5*(ux.values(i,j) + ux.values(i+1,j));
    
                if uxe >= 0
    
                    Ab(p,p) = Ab(p,p) + uxe*dy*dz;
    
                else
    
                    Ab(p,p+1) = Ab(p,p+1) + uxe*dy*dz;
    
                end
    
            end
            if j == 1
    
                uys = uy.boundary_bottom_values(i);
    
                if T.boundary_bottom == zeroGradient
    
                    Ab(p,p) = Ab(p,p) - uys*dx*dz;
    
                else
    
                    Ab(p,Nx*Ny+1) = Ab(p,Nx*Ny+1) + ...
                        uys*T.boundary_bottom_values(i)*dx*dz;
    
                end
    
            else
    
                uys = 0.5*(uy.values(i,j-1) + uy.values(i,j));
    
                if uys >= 0
    
                    Ab(p,p-Nx) = Ab(p,p-Nx) - uys*dx*dz;
    
                else
    
                    Ab(p,p) = Ab(p,p) - uys*dx*dz;
    
                end
            end
            if j == Ny

            uyn = uy.boundary_top_values(i);

            if T.boundary_top == zeroGradient

                Ab(p,p) = Ab(p,p) + uyn*dx*dz;

            else

                Ab(p,Nx*Ny+1) = Ab(p,Nx*Ny+1) - ...
                    uyn*T.boundary_top_values(i)*dx*dz;

            end

            else
    
                uyn = 0.5*(uy.values(i,j) + uy.values(i,j+1));
    
                if uyn >= 0
    
                    Ab(p,p) = Ab(p,p) + uyn*dx*dz;
    
                else
    
                    Ab(p,p+Nx) = Ab(p,p+Nx) + uyn*dx*dz;
    
                end
            end

    
            end
    
        end
end







function Ab = laplacian(alpha, T, dx, dy)
    dz = 1;
    zeroGradient = 0;
    fixedValue = 1;
    [Nx, Ny] = size(T.values);
    Ab = spalloc(Nx*Ny, Nx*Ny+1, 6*Nx*Ny);
    for i = 1:Nx   
        for j=1:Ny  
            p = (j-1)*Nx+i; 
            if i == 1
                alphaw= alpha.boundary_left_values(j);
                if T.boundary_left == fixedValue
                Ab(p,p)= Ab(p,p) -alphaw*dy*dz/(0.5*dx); 
                Ab(p,Nx*Ny+1) = Ab(p,Nx*Ny+1)  -alphaw*T.boundary_left_values(j)*dy*dz/(0.5*dx);
                end
            else
                alphaw= 0.5 * (alpha.values(i,j) + alpha.values(i-1,j));
                Ab(p,p)= Ab(p,p) -alphaw*dy*dz/dx;
                Ab(p,p-1) = alphaw*dy*dz/dx;
            end
            if i == Nx
                alphae= alpha.boundary_right_values(j);
                if T.boundary_right == fixedValue
                Ab(p,p)= Ab(p,p) -alphae*dy*dz/(0.5*dx);
                Ab(p,Nx*Ny+1) = Ab(p,Nx*Ny+1)  -alphae*T.boundary_right_values(j)*dy*dz/(0.5*dx);
                end
            else
                alphae = 0.5 * (alpha.values(i+1,j) + alpha.values(i,j));
                Ab(p,p)= Ab(p,p) -alphae*dy*dz/dx;
                Ab(p,p+1) = alphae*dy*dz/dx;
            end
            if j == 1
                alphas= alpha.boundary_bottom_values(i);
                if T.boundary_bottom == fixedValue
                Ab(p,p)= Ab(p,p) -alphas*dx*dz/(0.5*dy); % same asbefore
                Ab(p,Nx*Ny+1) = Ab(p,Nx*Ny+1)  -alphas*T.boundary_bottom_values(i)*dx*dz/(0.5*dy);
                end
            else
                alphas= 0.5 * (alpha.values(i,j) + alpha.values(i,j-1));
                Ab(p,p)= Ab(p,p) -alphas*dx*dz/dy;
                Ab(p,p-Nx) = alphas*dx*dz/dy;
            end
            if j == Ny
                alphan= alpha.boundary_top_values(i);
                if T.boundary_top == fixedValue
                Ab(p,p)= Ab(p,p) -alphan*dx*dz/(0.5*dy); 
                Ab(p,Nx*Ny+1) = Ab(p,Nx*Ny+1)  -alphan*T.boundary_top_values(i)*dx*dz/(0.5*dy);
                end
            else
                alphan= 0.5 * (alpha.values(i,j+1) + alpha.values(i,j));
                Ab(p,p)= Ab(p,p) -alphan*dx*dz/dy;
                Ab(p,p+Nx) = alphan*dx*dz/dy;
            end
        end
    end
end








function Ab = ddt(T, dt, dx, dy)
    dz = 1;
    [Nx,Ny] = size(T.values);
    Ab = spalloc(Nx*Ny, Nx*Ny+1, 6*Nx*Ny);
    for i = 1:Nx
        for j = 1:Ny
            p = (j-1)*Nx+i;
            Ab(p,p) = dx*dy*dz/dt ;
            Ab(p, Nx*Ny+1) =T.values(i,j)*dx*dy*dz/dt;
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





function plot2D(x,y,t,T)
    clf;
    imagesc(x,y,transpose(T.values));
    set(gca,'YDir','normal');
    colormap(jet(256));
    c = colorbar();
    c.Label.String= 'T(-)';
    
    xlabel("x (m)");
    ylabel("y (m)");
    title(['t = ' num2str(t) ' s']);
    pause(0.001);
end


