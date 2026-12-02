PS С:\Users\Пользователь> echo hello > hello.txt
PS С:\Users\Пользователь> scp -P 2221 hello.txt mvp-1@127.0.0.1:/home/mvp-1/
mvp-1@127.0.0.1's password:
hello.txt                                100%   16     5.2KB/s   00:00
PS C:\Users\Пользователь> scp -P 2221 mvp-1@127.0.0.1:/home/mvp-1/fromvm.txt .
mvp-1@127.0.0.1's password:
fromvm.txt                               100%    8     1.6KB/s   00:00
PS С:\Users\Пользователь> type fromvm.txt
from vm
