---
layout: page
title: "Process"
permalink: /library/linux-network/process/
toc: true
render_with_liquid: false
---

[← Linux & Network 목차](/library/linux-network/) · [기술 서재](/library/)

> Notion 원본 필기. LAB-IP는 실제 실습 주소를 가린 표기입니다. 인증정보 및 첨부 이미지 일부를 제외했습니다. 원문 실습 명령은 실행 전 환경을 확인하세요.

자원(CPU,Memory,Disk,Network) 소비에 대한 모니터링  
스케쥴러? 업무 자동화 (특정명령어)



프로세스: 현재 시스템에서 실행 중인 프로그램

ㄴ 프로그램이 코드집합이면 프로세스는 프로그램을 실행시켜 정적인 프로그램이 동적으로  
변환되어 실행되는 상태를 의미, 즉 컴퓨터에서 작업(동작) 중인 프로그램을 의미

```bash
[root@server1 etc]# ps -ef | grep httpd
root        1417       1  0 09:16 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
apache      3112    1417  0 09:16 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache      3113    1417  0 09:16 ?        00:00:04 /usr/sbin/httpd -DFOREGROUND
apache      3114    1417  0 09:16 ?        00:00:04 /usr/sbin/httpd -DFOREGROUND
apache      3121    1417  0 09:16 ?        00:00:04 /usr/sbin/httpd -DFOREGROUND
root       96040   11787  0 13:19 pts/0    00:00:00 grep --color=auto httpd
[root@server1 etc]# ls /proc/1417/
arch_status         environ            mem            personality   status
attr                exe                mountinfo      projid_map    syscall
autogroup           fd                 mounts         root          task
auxv                fdinfo             mountstats     sched         timens_offsets
cgroup              gid_map            net            schedstat     timers
clear_refs          io                 ns             sessionid     timerslack_ns
cmdline             ksm_merging_pages  numa_maps      setgroups     uid_map
comm                ksm_stat           oom_adj        smaps         wchan
coredump_filter     limits             oom_score      smaps_rollup
cpu_resctrl_groups  loginuid           oom_score_adj  stack
cpuset              map_files          pagemap        stat
cwd                 maps               patch_state    statm
[root@server1 etc]# systemctl stop httpd
[root@server1 etc]# ls /proc/1417/
ls: cannot access '/proc/1417/': No such file or directory
[root@server1 etc]# systemctl start httpd
[root@server1 etc]# ps -ef | grep httpd
root       97613       1  0 13:21 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     97737   97613  0 13:22 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     97738   97613  0 13:22 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     97739   97613  0 13:22 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     97764   97613  0 13:22 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
root       97965   11787  0 13:22 pts/0    00:00:00 grep --color=auto httpd
[root@server1 etc]# ls /proc/97613/
arch_status         environ            mem            personality   status
attr                exe                mountinfo      projid_map    syscall
autogroup           fd                 mounts         root          task
auxv                fdinfo             mountstats     sched         timens_offsets
cgroup              gid_map            net            schedstat     timers
clear_refs          io                 ns             sessionid     timerslack_ns
cmdline             ksm_merging_pages  numa_maps      setgroups     uid_map
comm                ksm_stat           oom_adj        smaps         wchan
coredump_filter     limits             oom_score      smaps_rollup
cpu_resctrl_groups  loginuid           oom_score_adj  stack
cpuset              map_files          pagemap        stat
cwd                 maps               patch_state    statm
[root@server1 etc]#

```

## 프로세스와 메모리에 차이점

프로세스와 스레드의 주요 차이점은 다음과 같습니다.  
프로세스는 일반적으로 독립적이지만, 스레드는 프로세스의 하위 집합으로 존재합니다.  
각 프로세스는 자체 메모리 공간을 가지며, 같은 프로세스에 속한 스레드는 같은 메모리를 공유합니다.  
프로세스는 무거운 작업입니다. 생성하고 종료하는 데 시간이 더 많이 걸립니다.  
프로세스 간의 컨텍스트 전환은 비용이 더 많이 듭니다.  
스레드 간 통신은 스레드에서 더 빠릅니다.

# 스레드를 쓰는이유


쿠팡에서 결제처리를 할때 초당 1만건 정도 발생한다 그래서 결제가 실패되면 안되니 그 작업을 스레드에 맡겨서 작업을 한다 트랜젝션이 실패되면 안되서 




> [원본 첨부 이미지 — 공개 검토 전]





> [원본 첨부 이미지 — 공개 검토 전]



# 프로세스 관리 명령

```bash
[root@server1 ~]# bash
bash: /root: Is a directory
bash: /root: Is a directory
[root@server1 ~]# cd
[root@server1 ~]# pstree -p | grep bash
           |-sshd(1310)-+-sshd-session(43058)---sshd-session(43062)---bash(43063)
           |            |-sshd-session(124550)---sshd-session(124563)-+-bash(124565)---bash(125073)-+-grep(125281)
           |            |                                             `-bash(124629)---sleep(125282)
[root@server1 ~]# bash
bash: /root: Is a directory
bash: /root: Is a directory
[root@server1 ~]# cd
[root@server1 ~]# pstree -p | grep bash
           |-sshd(1310)-+-sshd-session(43058)---sshd-session(43062)---bash(43063)
           |            |-sshd-session(124550)---sshd-session(124563)-+-bash(124565)---bash(125073)---bash(125494)-+-grep(125562)
           |            |                                             `-bash(124629)---sleep(125560)
[root@server1 ~]# exit
exit
[root@server1 ~]# pstree -p | grep bash
           |-sshd(1310)-+-sshd-session(43058)---sshd-session(43062)---bash(43063)
           |            |-sshd-session(124550)---sshd-session(124563)-+-bash(124565)---bash(125073)-+-grep(125748)
           |            |                                             `-bash(124629)---sleep(125746)
[root@server1 ~]# exit
exit
[root@server1 ~]# pstree -p | grep bash
           |-sshd(1310)-+-sshd-session(43058)---sshd-session(43062)---bash(43063)
           |            |-sshd-session(124550)---sshd-session(124563)-+-bash(124565)-+-grep(125865)
           |            |                                             `-bash(124629)---sleep(125863)
[root@server1 ~]#

-> 이렇게 세션으로 나뉘는 것을 볼수가 있다 


```

```bash

   #종료 -> 시스템, 프로세스, 컨테이너 등
   ㄴ 정상종료 -> graceful shutdown -> 1) SIGHUP / 15) SIGTERM
   ㄴ 비정상 종료 -> force shutdown -> 9) SIGKILL
 
        1) SIGHUP            9) SIGKILL           15) SIGTERM
        
    *ex) kill -9 _root의 PID**를 하면 원래 되던 LAB-IP-56-101이 안됨
  → 다시 **systemctl restart httpd**를 하면 살아남 
   (꺼졌는지 살아났는지는 kill을 하기 전과 후에 pschk httpd를 해서 보기)
만약 root가 아닌 애의 PID를 kill -9하면? self recovery가 되기 때문에 
다른 pid?로 바뀜

-> 자식 프로세스 중 하나를 kill -9 한 경우 자체 복구됨.
                         -> self-Healing 자체복구)
-> systemctl stop xxx → start xxx → restart=stop+start xxx(중단 후 재시작)
 → reload(무중단 재시작)
```

```bash
물리적 Memory -> process 작업공간

Swap -> 가상메모리(pagefile)

메모리에서 디스크 스왑으로 들어가는과정 Swap Out (SO)
디스크 스왑 에서 메모리로 들어가는과정 Swap In (SI)

# RAM과 Swap 사용량 확인
# available: 새 작업에 사용할 수 있는 메모리의 추정치
free -h
free -mt 

# 1초 간격으로 메모리·Swap 상태 확인
vmstat 1

# 메모리를 많이 쓰는 프로세스 확인
# 실행 후 Shift + M을 누르면 메모리 사용량 순으로 정렬
top

빈번하면
1.과대 메모리 프로세스 튜닝하여 공간확보
2.메모리 증설
```

# awk

```bash
[root@server1 ~]# cd bin/
[root@server1 bin]# ls
fw_disable.sh  fw_enavle.sh  perf_report.sh  start-proc.sh  time.sh
[root@server1 bin]# vi top_processes.sh
[root@server1 bin]# ./top_processes.sh
-bash: ./top_processes.sh: Permission denied
[root@server1 bin]# chmod 700 top_processes.sh
[root@server1 bin]# ./top_processes.sh
Top 5 CPU-Consuming Processes:
    PID COMMAND         %CPU
 124629 bash             0.3
   2170 gnome-shell      0.1
 124563 sshd-session     0.1
   3307 python3          0.1
   3298 pmdaproc         0.1

Top 5 Memory-Consuming Processes:
    PID COMMAND         %MEM
   2170 gnome-shell      6.1
   2878 mutter-x11-fram  2.6
   1204 firewalld        1.2
   2566 Xwayland         1.0
   2924 ibus-x11         1.0
[root@server1 bin]#

-------------------------------------------------------------------------------

[root@server1 bin]# vi srvmon.sh
[root@server1 bin]# chmod 744 srvmon.sh
[root@server1 bin]# ./srvmon.sh > s1_srvmon_$(date '+%y-%m-%d').txt

[root@server1 bin]# ssh LAB-IP-56-103
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
Web console: https://server3:9090/ or https://LAB-IP-2-15:9090/

Last login: Tue Oct 20 12:11:58 2026 from LAB-IP-56-1
[root@server3 ~]# pwd
/root
[root@server3 ~]# cd /BACKUP/
[root@server3 BACKUP]# mkdir -p server1/resource
[root@server3 BACKUP]# exit
logout
Connection to LAB-IP-56-103 closed.
[root@server1 bin]# scp s1_srvmon_$(date '+%y-%m-%dd').txt server3:/BACKUP/server1/resource
scp: stat local "s1_srvmon_26-10-21d.txt": No such file or directory
[root@server1 bin]# scp s1_srvmon_$(date '+%y-%m-%dd').txt server3:/BACKUP/server1/resource
scp: stat local "s1_srvmon_26-10-21d.txt": No such file or directory
[root@server1 bin]# scp s1_srvmon_$(date '+%y-%m-%d').txt server3:/BACKUP/server1/resource
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
s1_srvmon_26-10-21.txt                                                                                                                                                      100%  102   139.4KB/s   00:00
[root@server1 bin]# ssh server3
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
Web console: https://server3:9090/ or https://LAB-IP-2-15:9090/

Last login: Wed Oct 21 16:39:03 2026 from LAB-IP-56-101
[root@server3 ~]# cd /BACKUP/s
sar-complete/ server1/
[root@server3 ~]# cd /BACKUP/s
sar-complete/ server1/
[root@server3 ~]# cd /BACKUP/server1/resource/
[root@server3 resource]# ls-l
bash: ls-l: command not found...
[root@server3 resource]# ls
s1_srvmon_26-10-21.txt
[root@server3 resource]# cat s1_srvmon_26-10-21.txt
Memory          Disk            CPU
28.72%          13%             0.33%
28.78%          13%             0.31%
28.81%          13%             0.28%
28.81%          13%             0.26%
[root@server3 resource]#

쉘스크립트로 생성한 메모리 각각 관제 프로그램을 짜서 서버 3에만든 폴더에 저장시켜
본다
두번째는 원격으로 뿌려주는 실습이다

```

# 실습



> [원본 첨부 이미지 — 공개 검토 전]





> [원본 첨부 이미지 — 공개 검토 전]











<h1>
10/22 
</h1>



```bash
Stream DAta -> 예방 -> 예측

```
