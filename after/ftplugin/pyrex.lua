local map = require('util.ftmap')
map(
    'n',
    '<F5>',
    ':w<CR>:!cython -X language_level=3 %<CR>:!gcc -shared -pthread -fPIC -fwrapv -O2 -Wall -fno-strict-aliasing $(python3-config --includes) -o %<.so %<.c<CR>'
)
