! A module groups related functions, like a namespace
module sum_module
    use iso_fortran_env, only: dp => real64
    implicit none

    ! Generic name: Fortran picks the right version for each type
    interface add
        module procedure add_integers, add_reals
    end interface add

contains

    function add_integers(a, b) result(total)
        integer, intent(in) :: a, b
        integer :: total
        total = a + b
    end function add_integers

    function add_reals(a, b) result(total)
        real(dp), intent(in) :: a, b
        real(dp) :: total
        total = a + b
    end function add_reals

end module sum_module

program sum_example
    use sum_module
    implicit none

    print '(a, i0)', "add_integers(2, 3) = ", add_integers(2, 3)
    print '(a, i0)', "add(2, 3)          = ", add(2, 3)
    print '(a, f0.1)', "add(1.5, 2.2)      = ", add(1.5_dp, 2.2_dp)
end program sum_example