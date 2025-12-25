close all;
clear;
clc;

% Reading Data
bus_data=xlsread('IEEE123busdata.xlsx',1);
branch_data=xlsread('IEEE123busdata.xlsx',2);
gen_data = xlsread('IEEE123busdata.xlsx',3);
cost_data= xlsread('IEEE123busdata.xlsx',4);



%General Data
Tol_OPF=1e-9;
num_gen = length(gen_data(:,1));
num_bus = length(bus_data(:,1));
num_line = length(branch_data(:,1));
num_shunt =  length(branch_data(:,5));
num_load = length(bus_data(:,3));
Base_MVA = 1;
Slack_bus_num = 1;  % the slack bus number

%% %----------------------------------------------------------------------------
%Voltage matrix
Voltage_matrix = zeros(num_bus,4);
Voltage_matrix(:,1) = bus_data(:,5);
Voltage_matrix(:,2) = bus_data(:,6);
Voltage_matrix(:,3) = bus_data(:,8);
Voltage_matrix(:,4) = bus_data(:,7);

%Line matrix
Line_matrix = zeros(num_line,7);
Line_matrix(:,1:4) = branch_data(:,1:4);
Line_matrix(:,5) = zeros(num_line,1);
Line_matrix(:,6) = branch_data(:,5);
Line_matrix(:,7) = branch_data(:,6);
%Load matrix
Load_matrix = zeros(num_bus,3);
Load_matrix(:,1) = bus_data(:,1);
Load_matrix(:,2:3) = bus_data(:,3:4);



%generator matrix
Gen_matrix = zeros(num_gen,10);
Gen_matrix(:,1:3)= gen_data(:,1:3);
Gen_matrix(:,4)= gen_data(:,7);
Gen_matrix(:,5)= gen_data(:,6);
Gen_matrix(:,6)= gen_data(:,5);
Gen_matrix(:,7)= gen_data(:,4);
Gen_matrix(:,8)= cost_data(:,7);
Gen_matrix(:,9)= cost_data(:,6);
Gen_matrix(:,10)= cost_data(:,5);
Gen_matrix_24hour=repmat(Gen_matrix, 1, 1, 24);
PV_shape= [0 0 0 0 0 0 .1 .2 .3  .5  .8  .9  1.0  1.0  .99  .9  .7  .4  .1 0  0  0  0  0];
for i=1:24
    Gen_matrix_24hour(2:end,5,i)= Gen_matrix_24hour(2:end,5,i).*PV_shape(1,i);
end


%PU conversion
Gen_matrix(:,2)=Gen_matrix(:,2)/Base_MVA;
Gen_matrix(:,3)=Gen_matrix(:,3)/Base_MVA;
Gen_matrix(:,4)=Gen_matrix(:,4)/Base_MVA;
Gen_matrix(:,5)=Gen_matrix(:,5)/Base_MVA;
Gen_matrix(:,6)=Gen_matrix(:,6)/Base_MVA;
Gen_matrix(:,7)=Gen_matrix(:,7)/Base_MVA;
Load_matrix(:,2)=Load_matrix(:,2)/Base_MVA;
Load_matrix(:,3)=Load_matrix(:,3)/Base_MVA;
Voltage_matrix(:,2)=Voltage_matrix(:,2)*pi/180;

%%% 24 hour simulation %%%%
Theta_PF= zeros(num_bus,24);
Bus_Voltage_magnitude_PF= zeros(num_bus,24);
Pg_PF= zeros(num_gen,24);
Qg_PF= zeros(num_gen,24);
Theta= zeros(num_bus,24);
Bus_Voltage_magnitude= zeros(num_bus,24);
Pg= zeros(num_gen,24);
Qg= zeros(num_gen,24);

Load_matrix_24hour= repmat(Load_matrix, 1, 1, 24);
load_shape=[0.677, 0.6256, 0.6087, 0.5833, 0.58028, 0.6025, 0.657, 0.7477, 0.832, 0.88, 0.94, 0.989, 0.985, 0.98, 0.9898, 0.999, 1, 0.958, 0.936, 0.913, 0.876, 0.876, 0.828, 0.756];
for i=1:24
    Load_matrix_24hour(:,2:3,i)= Load_matrix_24hour(:,2:3,i).*load_shape(1,i);
end

Gen_matrix_24hour=repmat(Gen_matrix, 1, 1, 24);
PV_shape= [0 0 0 0 0 0 .1 .2 .3  .5  .8  .9  1.0  1.0  .99  .9  .7  .4  .1 0  0  0  0  0];
for i=1:24
    Gen_matrix_24hour(2:end,5,i)= Gen_matrix_24hour(2:end,5,i).*PV_shape(1,i);
end

%Lines
[Line_matrix]=GB_line_calc(Line_matrix,num_line);

%Setting initial conditions:
XX=zeros(2*num_bus+2*num_gen,1);
XX(1:num_bus,1)=Voltage_matrix(1:num_bus,2);
XX(num_bus+1:2*num_bus,1)=Voltage_matrix(1:num_bus,1);
XX(Slack_bus_num)=Voltage_matrix(Slack_bus_num,2)*pi/180;    %Set the slack node angle.
XX(2*num_bus+1:2*num_bus+num_gen,1)=Gen_matrix(:,2);
XX(2*num_bus+num_gen+1:2*num_bus+2*num_gen,1)=Gen_matrix(:,3);

%%% 24 hour power flow %%%%%
for ii=1:24
Load_matrix=Load_matrix_24hour(:,:,ii);
Gen_matrix= Gen_matrix_24hour(:,:,ii);
V1=1.0;
A1=0;
%% %upper and lower limit of variables
%Setting lower limits
lob=zeros(2*num_bus+2*num_gen,1);
lob(1,1)= A1;
lob(2:num_bus,1)= -pi;
lob(num_bus+1:2*num_bus,1)=[V1; Voltage_matrix(2:num_bus,3)];
lob((2*num_bus+1):(2*num_bus + num_gen),1)= Gen_matrix(1:num_gen,4);lob((2*num_bus+num_gen+1):(2*num_bus + 2*num_gen),1)=Gen_matrix(1:num_gen,6);

%Setting upper limits
upb=zeros(2*num_bus+2*num_gen,1);
upb(1,1)= A1;
upb(2:num_bus,1)= pi;
upb(num_bus+1:2*num_bus,1)=[V1; Voltage_matrix(2:num_bus,4)]; 
upb(2*num_bus+1:2*num_bus+num_gen,1)=Gen_matrix(1:num_gen,5);
upb(2*num_bus+num_gen+1:2*num_bus+2*num_gen,1)=Gen_matrix(1:num_gen,7);

%The PF analysis starts
t=cputime;
[Fval]= obj_PF(XX,Gen_matrix,num_gen,num_bus); %% for power flow
%[Fval]= obj_OPF(XX,Gen_matrix,num_gen,num_bus); %% for real power cost minimization
%[Fval]= obj_OPF_loss(XX,Gen_matrix,num_gen,num_bus,Line_matrix,num_line); %% for real power loss minimization
[ineq_cons,eq_cons]=cons_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load);    
options = optimset('LargeScale','off','Display','iter','algorithm','interior-point','TolCon',1e-6,'TolFun',Tol_OPF,'MaxIter', 1000,'MaxFunEvals',1000000);
%% for power flow 
[XX,fval,exitflag,output,lambda,grad,hessian] = fmincon(@(XX) obj_PF(XX,Gen_matrix,num_gen,num_bus),XX,[],[],[],[],lob,upb,...
    @(XX)cons_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load),options);



% %% for real power cost minimization
% %[XX,fval,exitflag,output,lambda,grad,hessian] = fmincon(@(XX) obj_OPF(XX,Gen_matrix,num_gen,num_bus),XX,[],[],[],[],lob,upb,...
% %@(XX)constraints_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load),options); 
%% for real power loss minimization
%[XX,fval,exitflag,output,lambda,grad,hessian] = fmincon(@(XX) obj_OPF_loss(XX,Gen_matrix,num_gen,num_bus,Line_matrix,num_line),XX,[],[],[],[],lob,upb,...
   % @(XX)cons_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load),options);


time=cputime-t;
disp('The CPU Time is:')
disp(time)



%% %%%%%%%%%%%%%%%%%%%%%%%%%% Saving the Output %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%VP = round(VP*10000)/10000;
Theta_PF(:,ii) = XX(1:num_bus).*180/pi;
Bus_Voltage_magnitude_PF(:,ii) = XX(num_bus+1:2*num_bus);
Pg_PF(:,ii)=Base_MVA*XX(2*num_bus+1:2*num_bus+num_gen,1);
Qg_PF(:,ii)=Base_MVA*XX(2*num_bus+num_gen+1:2*num_bus+2*num_gen,1);
end

%%%% OPF analysis starts %%%%%%%
for ii=1:24
Load_matrix=Load_matrix_24hour(:,:,ii);
Gen_matrix= Gen_matrix_24hour(:,:,ii);
V1=1.0;
A1=0;
%% %upper and lower limit of variables
%Setting lower limits
lob=zeros(2*num_bus+2*num_gen,1);
lob(1,1)= A1;
lob(2:num_bus,1)= -pi;
%lob(num_bus+1:2*num_bus,1)=[V1; Voltage_matrix(2:num_bus,3)];
lob(num_bus+1:2*num_bus,1)=[V1; 0.95*ones(num_bus-1,1)];
lob((2*num_bus+1):(2*num_bus + num_gen),1)= Gen_matrix(1:num_gen,4);
lob((2*num_bus+num_gen+1):(2*num_bus + 2*num_gen),1)=Gen_matrix(1:num_gen,6);

%Setting upper limits
upb=zeros(2*num_bus+2*num_gen,1);
upb(1,1)= A1;
upb(2:num_bus,1)= pi;
%upb(num_bus+1:2*num_bus,1)=[V1; Voltage_matrix(2:num_bus,4)]; 
upb(num_bus+1:2*num_bus,1)=[V1; 1.05*ones(num_bus-1,1)]; 
upb(2*num_bus+1:2*num_bus+num_gen,1)=Gen_matrix(1:num_gen,5);
upb(2*num_bus+num_gen+1:2*num_bus+2*num_gen,1)=Gen_matrix(1:num_gen,7);

%The OPF analysis starts
t=cputime;
%[Fval]= obj_PF(XX,Gen_matrix,num_gen,num_bus); %% for power flow
%[Fval]= obj_OPF(XX,Gen_matrix,num_gen,num_bus); %% for real power cost minimization
[Fval]= obj_OPF_loss(XX,Gen_matrix,num_gen,num_bus,Line_matrix,num_line); %% for real power loss minimization
[ineq_cons,eq_cons]=cons_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load);    
options = optimset('LargeScale','off','Display','iter','TolCon',1e-6,'TolFun',Tol_OPF,'MaxIter', 1000,'MaxFunEvals',1000000);
%% for power flow 
%[XX,fval,exitflag,output,lambda,grad,hessian] = fmincon(@(XX) obj_PF(XX,Gen_matrix,num_gen,num_bus),XX,[],[],[],[],lob,upb,...
  %  @(XX)cons_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load),options);



% %% for real power cost minimization
% %[XX,fval,exitflag,output,lambda,grad,hessian] = fmincon(@(XX) obj_OPF(XX,Gen_matrix,num_gen,num_bus),XX,[],[],[],[],lob,upb,...
% %@(XX)constraints_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load),options); 
%% for real power loss minimization
[XX,fval,exitflag,output,lambda,grad,hessian] = fmincon(@(XX) obj_OPF_loss(XX,Gen_matrix,num_gen,num_bus,Line_matrix,num_line),XX,[],[],[],[],lob,upb,...
   @(XX)cons_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load),options);


time=cputime-t;
disp('The CPU Time is:')
disp(time)



%% %%%%%%%%%%%%%%%%%%%%%%%%%% Saving the Output %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%VP = round(VP*10000)/10000;
Theta(:,ii) = XX(1:num_bus).*180/pi;
Bus_Voltage_magnitude(:,ii) = XX(num_bus+1:2*num_bus);
Pg(:,ii)=Base_MVA*XX(2*num_bus+1:2*num_bus+num_gen,1);
Qg(:,ii)=Base_MVA*XX(2*num_bus+num_gen+1:2*num_bus+2*num_gen,1);
end


%%%% after OPF and saving the Q set-points; the power flow %%%%%
%%% 24 hour power flow %%%%%
for ii=1:24
Load_matrix=Load_matrix_24hour(:,:,ii);
Gen_matrix= Gen_matrix_24hour(:,:,ii);
V1=1.0;
A1=0;
%% %upper and lower limit of variables
%Setting lower limits
lob=zeros(2*num_bus+2*num_gen,1);
lob(1,1)= A1;
lob(2:num_bus,1)= -pi;
lob(num_bus+1:2*num_bus,1)=[V1; 0.95*ones(num_bus-1,1)];
lob((2*num_bus+1):(2*num_bus + num_gen),1)= Gen_matrix(1:num_gen,4);
lob((2*num_bus+num_gen+1):(2*num_bus + 2*num_gen),1)=Qg(:,ii)/Base_MVA;

%Setting upper limits
upb=zeros(2*num_bus+2*num_gen,1);
upb(1,1)= A1;
upb(2:num_bus,1)= pi;
upb(num_bus+1:2*num_bus,1)=[V1; Voltage_matrix(2:num_bus,4)]; 
upb(2*num_bus+1:2*num_bus+num_gen,1)=Gen_matrix(1:num_gen,5);
upb(2*num_bus+num_gen+1:2*num_bus+2*num_gen,1)=Qg(:,ii)/Base_MVA;

%The PF analysis starts
t=cputime;
[Fval]= obj_PF(XX,Gen_matrix,num_gen,num_bus); %% for power flow
%[Fval]= obj_OPF(XX,Gen_matrix,num_gen,num_bus); %% for real power cost minimization
%[Fval]= obj_OPF_loss(XX,Gen_matrix,num_gen,num_bus,Line_matrix,num_line); %% for real power loss minimization
[ineq_cons,eq_cons]=cons_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load);    
options = optimset('LargeScale','off','Display','iter','TolCon',1e-6,'TolFun',Tol_OPF,'MaxIter', 1000,'MaxFunEvals',1000000);
%% for power flow 
[XX,fval,exitflag,output,lambda,grad,hessian] = fmincon(@(XX) obj_PF(XX,Gen_matrix,num_gen,num_bus),XX,[],[],[],[],lob,upb,...
    @(XX)cons_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load),options);



% %% for real power cost minimization
% %[XX,fval,exitflag,output,lambda,grad,hessian] = fmincon(@(XX) obj_OPF(XX,Gen_matrix,num_gen,num_bus),XX,[],[],[],[],lob,upb,...
% %@(XX)constraints_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load),options); 
%% for real power loss minimization
%[XX,fval,exitflag,output,lambda,grad,hessian] = fmincon(@(XX) obj_OPF_loss(XX,Gen_matrix,num_gen,num_bus,Line_matrix,num_line),XX,[],[],[],[],lob,upb,...
   % @(XX)cons_OPF(XX,Voltage_matrix,Slack_bus_num,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load),options);


time=cputime-t;
disp('The CPU Time is:')
disp(time)



%% %%%%%%%%%%%%%%%%%%%%%%%%%% Saving the Output %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%VP = round(VP*10000)/10000;
Theta_PF_a(:,ii) = XX(1:num_bus).*180/pi;
Bus_Voltage_magnitude_PF_a(:,ii) = XX(num_bus+1:2*num_bus);
Pg_PF_a(:,ii)=Base_MVA*XX(2*num_bus+1:2*num_bus+num_gen,1);
Qg_PF_a(:,ii)=Base_MVA*XX(2*num_bus+num_gen+1:2*num_bus+2*num_gen,1);
end



 figure(1)
 bus_number=1:1:num_bus;
 plot(bus_number,Bus_Voltage_magnitude_PF);
 xlabel('Bus Number');
 ylabel('V(p.u.)');
 title('Voltage profile of PF')
 figure(2)
 bus_number=1:1:num_bus;
 plot(bus_number,Bus_Voltage_magnitude);
 xlabel('Bus Number');
 ylabel('V(p.u.)');
 title('Voltage profile of OPF')
  figure(3)
 bus_number=1:1:num_bus;
 plot(bus_number,Bus_Voltage_magnitude_PF_a);
 xlabel('Bus Number');
 ylabel('V(p.u.)');
 title('Voltage profile of PF after control')
 %%% %%%% functions %%%%%%%%%%%%%%%%%%%%%
 
function [Line_matrix]=GB_line_calc(Line_matrix,num_line)

Line_matrix(:,7:10)=0;


% Calculation of G.
for i=1:num_line
        G=Line_matrix(i,3)/( (Line_matrix(i,3)^2) + (Line_matrix(i,4)^2) );      
        Line_matrix(i,7)=G;                                        % Gkk
        Line_matrix(i,8)=-G;                                       % Gkm
end

% Calculation of B.
for i=1:num_line
        B=(Line_matrix(i,4))/( (Line_matrix(i,3)^2) + (Line_matrix(i,4)^2) );    
        Line_matrix(i,9)=(Line_matrix(i,6)/2)-B;                          % Bkk        
        Line_matrix(i,10)=B;                                       % Bkm
end
end

%%% objective power flow %%%%%
function f = obj_PF(XX,Gen_matrix,num_gen,num_bus)
k=1;
f=0; 
end

%%% objective OPF cost minimization %%%%
function f = obj_OPF(XX,Gen_matrix,num_gen,num_bus)
k=1;
f=0;
for k=1:num_gen
    send=Gen_matrix(k,1);
    f=f+Gen_matrix(k,8)+Gen_matrix(k,9)*XX(2*num_bus+k,1)+Gen_matrix(k,10)*((XX(2*num_bus+k,1))^2);
end   
end


function f = obj_OPF_loss(XX,Gen_matrix,num_gen,num_bus,Line_matrix,num_line)

Pinj_send=zeros(num_bus,1);
Pinj_rec=zeros(num_bus,1);
%[Pinj]=PinjectedLines(VP,nb,Line,nli,Pinj);
% f = sum(Pinj);
for k=1:num_line
    sen=Line_matrix(k,1);
    re=Line_matrix(k,2);
    
    Gkk=Line_matrix(k,7);
    Gkm=Line_matrix(k,8);
    Bkk=Line_matrix(k,9);
    Bkm=Line_matrix(k,10);
    

    Ak=XX(sen,1);
    Am=XX(re,1);
    Vk=XX(num_bus+sen,1);
    Vm=XX(num_bus+re,1);

    for j=1:2
      if j==1
      Pk=(Vk^2)*Gkk+Vk*Vm*(Gkm*cos(Ak-Am)+Bkm*sin(Ak-Am));   
      Pinj_send(sen,1)=Pinj_send(sen,1)+Pk;
      end
      if j==2
      Pk=(Vk^2)*Gkk+Vk*Vm*(Gkm*cos(Ak-Am)+Bkm*sin(Ak-Am));   
      Pinj_rec(sen,1)=Pinj_rec(sen,1)+Pk;   
      end
      aux=sen;
      sen=re;
      re=aux;
      aux=Vk;
      Vk=Vm;
      Vm=aux;
      aux=Ak;
      Ak=Am;
      Am=aux;
     end
    
end
P_defference= Pinj_send - Pinj_rec;
f=sum(P_defference);
end

function [ineq_cons,eq_cons]=cons_OPF(XX,Voltage_matrix,Slack_bus_number,Gen_matrix,Load_matrix,Line_matrix,num_bus,num_gen,num_line,num_load)
%%%%%%%% EQUALITY CONSTRAINTS %%%%%%%%%%%%%

% % Nodal active power balance equality constraints (Pg-Pd-Pinj=0)
eq_cons(1:num_bus,1)=P_gen(XX,Gen_matrix,num_bus,num_gen)-P_load(Load_matrix,num_bus,num_load)-P_inj(XX,num_bus,Line_matrix,num_line);
% Nodal reactive power balance equality constraints (Qg-Qd-Qinj=0)
eq_cons(num_bus+1:2*num_bus,1)=Q_gen(XX,Gen_matrix,num_bus,num_gen)-Q_load(Load_matrix,num_bus,num_load)-Q_inj(XX,num_bus,Line_matrix,num_line);
%fix the slack node angle;
eq_cons(2*num_bus+1,1)=XX(Slack_bus_number)-Voltage_matrix(Slack_bus_number,2);
ineq_cons=[];
end
function [Pgen]=P_gen(XX,Gen_matrix,num_bus,num_gen)
Pgen=zeros(num_bus,1);
for k=1:num_gen
    send=Gen_matrix(k,1);
    Pgen(send,1)=Pgen(send,1)+XX(2*num_bus+k,1);
end 
end
function [P_load]=P_load(Load_matrix,num_bus,num_load)
P_load=zeros(num_bus,1);
for k=1:num_load
    send=Load_matrix(k,1);
    P_load(send,1)=P_load(send,1)+Load_matrix(k,2);
end
end

function [P_inj]=P_inj(XX,num_bus,Line_matrix,num_line)
P_inj=zeros(num_bus,1);
for k=1:num_line
    sen=Line_matrix(k,1);
    re=Line_matrix(k,2);
    
    Gkk=Line_matrix(k,7);
    Gkm=Line_matrix(k,8);
    Bkk=Line_matrix(k,9);
    Bkm=Line_matrix(k,10);
    
    Ak=XX(sen,1);
    Am=XX(re,1);
    Vk=XX(num_bus+sen,1);
    Vm=XX(num_bus+re,1);

    for j=1:2
      Pk=(Vk^2)*Gkk+Vk*Vm*(Gkm*cos(Ak-Am)+Bkm*sin(Ak-Am));   
      P_inj(sen,1)=P_inj(sen,1)+Pk; 
      aux=sen;
      sen=re;
      re=aux;
      aux=Vk;
      Vk=Vm;
      Vm=aux;
      aux=Ak;
      Ak=Am;
      Am=aux;
    end
    
end
end

function [Q_gen]=Q_gen(XX,Gen_matrix,num_bus,num_gen)

Q_gen=zeros(num_bus,1);                      
for k=1:num_gen
    send=Gen_matrix(k,1);
    Q_gen(send,1)=Q_gen(send,1)+XX(2*num_bus+num_gen+k,1);
end
end

function [Q_load]=Q_load(Load_matrix,num_bus,num_load)
Q_load=zeros(num_bus,1);
for k=1:num_load
    send=Load_matrix(k,1);
    Q_load(send,1)=Q_load(send,1)+Load_matrix(k,3);
end
end

function [Q_inj]=Q_inj(XX,num_bus,Line_matrix,num_line)
Q_inj=zeros(num_bus,1);
for k=1:num_line
    sen=Line_matrix(k,1);
    re=Line_matrix(k,2);
    
    Gkk=Line_matrix(k,7);
    Gkm=Line_matrix(k,8);
    Bkk=Line_matrix(k,9);
    Bkm=Line_matrix(k,10);
    

    Ak=XX(sen,1);
    Am=XX(re,1);
    Vk=XX(num_bus+sen,1);
    Vm=XX(num_bus+re,1);


    for j=1:2  
      Qk=-(Vk^2)*Bkk+Vk*Vm*(Gkm*sin(Ak-Am)-Bkm*cos(Ak-Am));  
      Q_inj(sen,1)=Q_inj(sen,1)+Qk;       
      aux=sen;
      sen=re;
      re=aux;
      aux=Vk;
      Vk=Vm;
      Vm=aux;
      aux=Ak;
      Ak=Am;
      Am=aux;
    end    
end
end