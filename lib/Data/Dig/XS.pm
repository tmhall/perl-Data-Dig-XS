package Data::Dig::XS;

use strict;
use warnings;

our $VERSION = '0.002';

use XSLoader ();

XSLoader::load( 'Data::Dig::XS', $VERSION );

1;

__END__

=head1 NAME

Data::Dig::XS - the walk of Data::Dig in XS, an optional speed-up

=head1 DESCRIPTION

Not written yet.  The design is at
L<https://github.com/tmhall/perl-Data-Dig/issues/76>.

=head1 SEE ALSO

L<Data::Dig> has the functions and their documentation.  It is pure Perl, and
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
