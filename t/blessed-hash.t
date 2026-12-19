use strict;
use warnings;

use Test::More 0.88;
use Test::Fatal;

# The XS implementation of Params::Util::_HASH0 accepts blessed hash
# references, while the pure-Perl version (and the documentation) reject them
# (RT#75561). That made -deprecations validation depend on whether
# Params::Util happened to be built with a compiler.

## no critic (BuiltinFunctions::ProhibitStringyEval, ErrorHandling::RequireCheckingReturnValueOfEval)

like(
    exception {
        eval
            q{package Blessed; use Package::DeprecationManager -deprecations => bless( { 'Blessed::foo' => '0.01' }, 'Some::Class' ); 1}
            or die $@;
    },
    qr/^\QYou must provide a hash reference -deprecations parameter when importing Package::DeprecationManager/,
    'a blessed hash reference is rejected as -deprecations'
);

is(
    exception {
        eval
            q{package Unblessed; use Package::DeprecationManager -deprecations => { 'Unblessed::foo' => '0.01' }; 1}
            or die $@;
    },
    undef,
    'a plain hash reference is accepted as -deprecations'
);

like(
    exception {
        eval
            q{package Arrayref; use Package::DeprecationManager -deprecations => [ 'Arrayref::foo' => '0.01' ]; 1}
            or die $@;
    },
    qr/^\QYou must provide a hash reference -deprecations parameter when importing Package::DeprecationManager/,
    'an array reference is rejected as -deprecations'
);

done_testing();
