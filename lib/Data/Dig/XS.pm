package Data::Dig::XS;

use strict;
use warnings;

our $VERSION = '0.008';

use XSLoader ();

XSLoader::load( 'Data::Dig::XS', $VERSION );

# Of the call to Data::Dig::_dig_generic in XS.xs. Data::Dig uses this module
# only if its own number is the same
sub handover_version {
    return 1;
}

1;

__END__

=head1 NAME

Data::Dig::XS - the walk of Data::Dig in XS, an optional speed-up

=head1 SYNOPSIS

    # Data::Dig uses Data::Dig::XS when it is installed
    use Data::Dig qw(dig);

    my $city = dig( $order, qw(customer address city) );

    # XS, or PP if it uses its own functions
    print Data::Dig->backend;

=head1 DESCRIPTION

Data::Dig::XS makes C<dig> and C<dig_m>, the functions of L<Data::Dig>, faster.
Install it, and load Data::Dig as before: there is nothing in this module to
call.

It takes the common steps in C: a method found on an object, a key of a plain
hash and an index of a plain array. Data::Dig takes the rest, such as an
C<AUTOLOAD> method, a class name, a tied hash or an object that overloads
C<@{}>, and throws the errors, so those walks are no faster.

=head1 CAVEATS

In a method that a step calls, C<caller> gives the package that called C<dig> or
C<dig_m>. With the pure-Perl version in Data::Dig, it gives C<Data::Dig>.

The XS version leaves the less common kinds of steps, such as an C<AUTOLOAD>
method, to Data::Dig; see L</DESCRIPTION>. When a walk reaches one, Data::Dig
takes over the rest of the walk, and C<caller> gives C<Data::Dig> from there on.

A recursive method that calls itself through C<dig> or C<dig_m>, such as a
C<root> method that returns C<dig( $self, qw(parent root) ) || $self>, crashes
Perl at about 8,000 levels deep, with a stack of 8 MB. With the pure-Perl version
in Data::Dig, it works at 100,000.

=head1 SEE ALSO

L<Data::Dig> has the functions and their documentation. It is pure Perl, and
doesn't need this module.

=head1 SUPPORT

Report bugs at L<https://github.com/tmhall/perl-Data-Dig-XS/issues>.  Report security vulnerabilities as L<https://github.com/tmhall/perl-Data-Dig-XS/security/policy> says.

=head1 SOURCE

L<https://github.com/tmhall/perl-Data-Dig-XS>

=head1 AUTHOR

Miller Hall E<lt>tmhall@cpan.orgE<gt>

=head1 COPYRIGHT AND LICENSE

This software is copyright (c) 2026 by Miller Hall E<lt>tmhall@cpan.orgE<gt>.

This library is free software; you can redistribute it and/or modify it under
the same terms as Perl itself.

See L<https://dev.perl.org/licenses/>

=cut
