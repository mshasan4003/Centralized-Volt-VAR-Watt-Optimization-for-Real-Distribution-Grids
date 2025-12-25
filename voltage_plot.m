V_before = xlsread('V_profile.xlsx',1);
V_before_max= max(V_before);
V_before_min= min(V_before);
V_before_avg = mean(V_before);
V_after = xlsread('V_profile.xlsx',2);
V_after_max= max(V_after);
V_after_min= min(V_after);
V_after_avg=mean(V_after);
t=0:1:24;
figure(1)
tiledlayout(2,1);
nexttile;
plot(V_before','color','b');
hold on;
plot(V_before_max,'color','r');
hold on;
plot(V_before_min,'color','r');
hold on;
plot(V_before_avg,'color','k');
hold on;
grid on;
title('(a)');
ylabel('V(pu)');


%xlabel('Bus no.');
nexttile;
plot(V_after','color','b');
hold on;
plot(V_after_max,'color','r');
hold on;
plot(V_after_min,'color','r');
hold on;
plot(V_after_avg,'color','k');
hold on;
grid on;
title('(b)');
ylabel('V(pu)');
xlabel('Time (hours)');

% figure(2)
% tiledlayout(2,1);
% nexttile;
% plot(V_before_max, 'color', 'r');
% hold on;
% grid on;
% plot(V_before_min, 'color', 'b');
% ylim([0.85 1.06]);
% title('Before the proposed control');
% ylabel('V(pu)');
% xlabel('Hour');
% legend('V-max','V-min')
% nexttile;
% plot(V_after_max, 'color', 'r');
% hold on;
% grid on;
% plot(V_after_min, 'color', 'b');
% ylim([0.85 1.06]);
% title('After the proposed control');
% ylabel('V(pu)');
% xlabel('Hour');
% legend('V-max','V-min')

figure(3)
tiledlayout(1,2);
V_before_error = abs(1-V_before)*100;
V_before_vd_max = max(V_before_error);
V_after_error = abs(1-V_after)*100;
V_after_vd_max = max(V_after_error);
% tiledlayout(2,2);
% nexttile;
% plot(V_before_error);
% title('Before the proposed control');
% ylabel('VD (%)');
% xlabel('Bus no.');
% nexttile;
% plot(V_after_error);
% title('After the proposed control');
% ylabel('VD(%)');
% xlabel('Bus no.');
nexttile;
bar(V_before_vd_max);
ylim([0 12]);
title('Before the proposed control');
ylabel('Max. (%) deviation');
xlabel('Hour');
nexttile;
bar(V_after_vd_max);
ylim([0 12]);
title('After the proposed control');
ylabel('Max. (%) deviation');
xlabel('Hour');





