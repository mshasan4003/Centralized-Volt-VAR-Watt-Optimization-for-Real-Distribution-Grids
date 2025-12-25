P_before = xlsread('PQ_result.xlsx',1);
P_after = xlsread('PQ_result.xlsx',2);
Q_before = xlsread('PQ_result.xlsx',3);
Q_after = xlsread('PQ_result.xlsx',4);

tiledlayout(2,2);
nexttile;
plot(P_before);
title('Before volt/var control');
ylabel('P(kW)');
xlabel('PV no.');
nexttile;
plot(P_after);
title('after volt/var control');
ylabel('P(kW)');
xlabel('PV no.');
nexttile;
plot(Q_before);
ylabel('Q(kVar)');
xlabel('PV no.');
nexttile;
plot(Q_after);
ylabel('Q(kVar)');
xlabel('PV no.');


P_before_34= P_before(34,:);
P_after_34= P_after(34,:);
Q_before_34= Q_before(34,:);
Q_after_34= Q_after(34,:);
tiledlayout(2,2);
nexttile;
plot(P_before_34,'color','r');
title('Before volt/var control');
ylabel('P(kW)');
xlabel('Hour');
nexttile;
plot(P_after_34,'color','b');
title('after volt/var control');
ylabel('P(kW)');
xlabel('Hour');
nexttile;
plot(Q_before_34,'color','r');
ylabel('Q(kVar)');
xlabel('Hour');
nexttile;
plot(Q_after_34,'color','b');
ylabel('Q(kVar)');
xlabel('Hour');


P_before_166= P_before(166,:);
P_after_166= P_after(166,:);
Q_before_166= Q_before(166,:);
Q_after_166= Q_after(166,:);
tiledlayout(2,2);
nexttile;
plot(P_before_166,'color','r');
title('Before volt/var control');
ylabel('P(kW)');
xlabel('Hour');
nexttile;
plot(P_after_166,'color','b');
title('after volt/var control');
ylabel('P(kW)');
xlabel('Hour');
nexttile;
plot(Q_before_166,'color','r');
ylabel('Q(kVar)');
xlabel('Hour');
nexttile;
plot(Q_after_166,'color','b');
ylabel('Q(kVar)');
xlabel('Hour');


P_before_275= P_before(275,:);
P_after_275= P_after(275,:);
Q_before_275= Q_before(275,:);
Q_after_275= Q_after(275,:);
tiledlayout(2,2);
nexttile;
plot(P_before_275,'color','r');
title('Before volt/var control');
ylabel('P(kW)');
xlabel('Hour');
nexttile;
plot(P_after_275,'color','b');
title('after volt/var control');
ylabel('P(kW)');
xlabel('Hour');
nexttile;
plot(Q_before_275,'color','r');
ylabel('Q(kVar)');
xlabel('Hour');
nexttile;
plot(Q_after_275,'color','b');
ylabel('Q(kVar)');
xlabel('Hour');




