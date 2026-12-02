15:57:10 vicxiiy ~/lab3 $ sudo groupadd project
15:58:52 vicxiiy ~/lab3 $ sudo usermod -aG project ul
15:59:28 vicxiiy ~/lab3 $ sudo usermod -aG project u2
15:59:46 vicxiiy ~/lab3 $ id ul
uid=1002(ul) gid=1002(ul) groups=1002(ul), 1007(project)
15:59:51 vicxiiy ~/lab3 $ id u2
uid=1003(u2) gid=1003(u2) groups=1003(u2),1007(project)
15:59:56 vicxiiy ~/lab3 $ for u in ul u2; do id "$u"; done
uid=1002(ul) gid=1002(ul) groups=1002(ul),1007(project)
uid=1003(u2) gid=1003(u2) groups=1003(u2),1007(project)
20:06:56 vicxiiy ~/lab3 $ getent passwd ul u2
ul:x:1002:1002::/home/ul:/bin/bash
u2:x:1003:1003::/home/u2:/bin/bash
20:07:30 vicxiiy ~/lab3 $ getent group project
project:x:1007:ul,u2
20:07:48 vicxiiy ~/lab3 $ sudo grep -E "^(ul|u2):" /etc/shadow
[sudo] password for vicxiiy:
ul:$y$j9T$g1UxT82jMruybFh5ZXesI$8iGIvp/x21E03W5x/bS5ARwj23aZkpmk7kRSxxT3cu0:20773:0:99999:7:::
u2:$y$j9T$48DbHpYc9U.iWJCzGJyYY1$72sETnVZYpwoyipOWRFbGHtEu.q0IilROdXFwlxQYwA:20773:0:99999:7:::
