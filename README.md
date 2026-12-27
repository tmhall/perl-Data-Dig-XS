# Data::Dig::XS

The walk of [Data::Dig](https://github.com/tmhall/perl-Data-Dig) in XS, an
optional speed-up. Data::Dig is pure Perl, and doesn't need this module.

Data::Dig uses it when it is installed: there is nothing in it to call. The
design is in
[tmhall/perl-Data-Dig#76](https://github.com/tmhall/perl-Data-Dig/issues/76).

# INSTALLATION

Data::Dig::XS needs Perl 5.8.1 or later and a C compiler. From a checkout:

    perl Makefile.PL
    make
    make test
    make install
