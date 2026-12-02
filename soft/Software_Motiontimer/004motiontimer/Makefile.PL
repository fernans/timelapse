use ExtUtils::MakeMaker;
# See lib/ExtUtils/MakeMaker.pm for details of how to influence
# the contents of the Makefile that is written.
WriteMakefile(
    'NAME'              => 'OpenMoco::Interface::Motiontimer5',
    'VERSION_FROM'      => 'lib/OpenMoco/Interface/Motiontimer5.pm', # finds $VERSION
    'PREREQ_PM'		=> { }, # e.g., Module::Name => 1.1
    ($] >= 5.005 ?    ## Add these new keywords supported since 5.005
      (ABSTRACT_FROM => 'lib/OpenMoco/Interface/Motiontimer5.pm', # retrieve abstract from module
       AUTHOR     => 'c.a. church') : ()),
);
