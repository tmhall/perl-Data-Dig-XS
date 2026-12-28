use strict;
use warnings;

# How long dig and dig_m take, against the guarded chains they replace, such as
# $item && $item->next && $item->next->name (#4). A walk and its chain are timed
# in the same run, so the ratio holds on any machine. prove -v shows the times.
#
# Data::Dig is never loaded, so nothing here can be its own walk: a step handed
# over to it would die.

use Test::More tests => 2;

use Benchmark qw(timethese);
use English qw(-no_match_vars);
use FindBin ();

use Data::Dig::XS;

use lib "$FindBin::Bin/../t/lib";
use Local::Item;

# As v5.44.0; before 5.10, $^V interpolates as characters, not digits
my $perl_version = sprintf 'v%vd', $PERL_VERSION;

# CPU seconds to run each walk for. Benchmark warns below 0.4
my $cpu_seconds = 0.5;

# A walk of a hash takes about as long as calling the sub that is timed, so
# each call takes many walks
my $walks_per_call = 1_000;

# Mostly for differences between machines. Runs on one machine differ by about
# 5%, and now and then by 20%
my $tolerance = 0.25;

my $item  = Local::Item->new( next => Local::Item->new( next => Local::Item->new( name => 'lamp' ) ) );
my $order = { customer => { address => { city => 'lamp' } } };
my $rows  = [ undef, [ [ undef, undef, 'lamp' ] ] ];

my %timed_sub_named = (
    'methods, guarded chain'       => \&guarded_chain_of_methods,
    'methods, dig'                 => \&dig_methods,
    'methods, dig_m'               => \&dig_m_methods,
    'hash keys, guarded chain'     => \&guarded_chain_of_hash_keys,
    'hash keys, dig'               => \&dig_hash_keys,
    'array indexes, guarded chain' => \&guarded_chain_of_array_indexes,
    'array indexes, dig_m'         => \&dig_m_array_indexes,
);

# A walk that went wrong could be fast for that reason alone
subtest 'each walk finds what its guarded chain does' => sub {
    plan tests => scalar keys %timed_sub_named;

    for my $name ( sort keys %timed_sub_named ) {
        is( $timed_sub_named{$name}->(), 'lamp', $name );
    }
};

subtest 'dig(...) and dig_m(...) take as long as expected, against the guarded chain' => sub {

    # Each walk's time, as a multiple of its guarded chain's, on the latest
    # stable Perl, which CI runs xt on. A change that moves it fails, in either
    # direction: update it when that was the change's aim.
    my @cases = (
        { steps => 'methods',       function_name => 'dig',   expected_times_as_long => 0.75 },
        { steps => 'methods',       function_name => 'dig_m', expected_times_as_long => 0.75 },
        { steps => 'hash keys',     function_name => 'dig',   expected_times_as_long => 1.3 },
        { steps => 'array indexes', function_name => 'dig_m', expected_times_as_long => 1.45 },
    );

    plan tests => scalar @cases;

    my $results_named = timethese( -$cpu_seconds, \%timed_sub_named, 'none' );

    note "Perl $perl_version";

    for my $case (@cases) {
        my $steps                  = $case->{steps};
        my $function_name          = $case->{function_name};
        my $expected_times_as_long = $case->{expected_times_as_long};

        my $walk_ns       = nanoseconds_per_walk( $results_named->{"$steps, $function_name"} );
        my $guarded_ns    = nanoseconds_per_walk( $results_named->{"$steps, guarded chain"} );
        my $times_as_long = $walk_ns / $guarded_ns;

        note sprintf '%-13s  %-5s %4.0f ns  guarded chain %4.0f ns  %.2f times as long',
            $steps, $function_name, $walk_ns, $guarded_ns, $times_as_long;

    SKIP: {
            # Blead's speed moves between commits; the times above still show it
            skip "$function_name(...)'s speed isn't checked on a development Perl, $perl_version", 1 if is_development_perl();

            my $lowest            = $expected_times_as_long * ( 1 - $tolerance );
            my $highest           = $expected_times_as_long * ( 1 + $tolerance );
            my $percent_tolerance = 100 * $tolerance;

            ok( $times_as_long >= $lowest && $times_as_long <= $highest,
                "$steps: $function_name(...) takes $expected_times_as_long times as long as the guarded chain, give or take $percent_tolerance%"
              )
                or diag sprintf( 'It took %.2f times as long, on Perl %s.', $times_as_long, $perl_version ),
                "\nIf the change was meant to make it faster or slower, update expected_times_as_long.";
        }
    }
};

# What is timed: each takes $walks_per_call walks, and returns what the last found

sub guarded_chain_of_methods {
    my $found;

    for my $walk_number ( 1 .. $walks_per_call ) {
        $found = $item && $item->next && $item->next->next && $item->next->next->name;
    }

    return $found;
}

sub dig_methods {
    my $found;

    for my $walk_number ( 1 .. $walks_per_call ) {
        $found = Data::Dig::XS::dig( $item, qw(next next name) );
    }

    return $found;
}

sub dig_m_methods {
    my $found;

    for my $walk_number ( 1 .. $walks_per_call ) {
        $found = Data::Dig::XS::dig_m( $item, qw(next next name) );
    }

    return $found;
}

sub guarded_chain_of_hash_keys {
    my $found;

    for my $walk_number ( 1 .. $walks_per_call ) {
        $found = $order && $order->{customer} && $order->{customer}{address} && $order->{customer}{address}{city};
    }

    return $found;
}

sub dig_hash_keys {
    my $found;

    for my $walk_number ( 1 .. $walks_per_call ) {
        $found = Data::Dig::XS::dig( $order, qw(customer address city) );
    }

    return $found;
}

sub guarded_chain_of_array_indexes {
    my $found;

    for my $walk_number ( 1 .. $walks_per_call ) {
        $found = $rows && $rows->[1] && $rows->[1][0] && $rows->[1][0][2];
    }

    return $found;
}

sub dig_m_array_indexes {
    my $found;

    for my $walk_number ( 1 .. $walks_per_call ) {
        $found = Data::Dig::XS::dig_m( $rows, 1, 0, 2 );
    }

    return $found;
}

sub nanoseconds_per_walk {
    my ($result) = @_;

    my $nanoseconds_per_walk = 1e9 * $result->cpu_p / ( $result->iters * $walks_per_call );

    return $nanoseconds_per_walk;
}

# Perl's development releases, and blead, have an odd minor version
sub is_development_perl {
    my ($minor_version) = $perl_version =~ /\A v \d+ [.] (\d+) /x;

    my $is_development_perl = $minor_version % 2;

    return $is_development_perl;
}
