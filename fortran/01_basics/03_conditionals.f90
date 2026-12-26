program conditionals
    use iso_fortran_env, only: dp => real64
    implicit none

    integer :: n

    ! if / else if / else
    print '(a, a)', " 3.5 is ", sign_name(3.5_dp)
    print '(a, a)', "-2.0 is ", sign_name(-2.0_dp)
    print '(a, a)', " 0.0 is ", sign_name(0.0_dp)

    ! Logical operators: .and., .or., .not.
    n = 12
    if (mod(n, 2) == 0 .and. n > 10) then
        print '(i0, a)', n, " is even and greater than 10"
    end if

    ! merge works like a ternary: merge(if_true, if_false, condition)
    print '(i0, a, a)', n, " is ", merge("even", "odd ", mod(n, 2) == 0)

    ! select case compares one value against several cases
    print '(i0, a, a)', n, " is ", describe(n)
    print '(i0, a, a)', 150, " is ", describe(150)

contains

    ! Functions defined inside the program, after "contains"
    function sign_name(x) result(name)
        real(dp), intent(in) :: x
        character(len=:), allocatable :: name

        if (x > 0.0_dp) then
            name = "positive"
        else if (x < 0.0_dp) then
            name = "negative"
        else
            name = "zero"
        end if
    end function sign_name

    function describe(k) result(text)
        integer, intent(in) :: k
        character(len=:), allocatable :: text

        select case (k)
        case (0)
            text = "zero"
        case (:-1)
            text = "negative"
        case (1:9)
            text = "a single digit"
        case (10:99)
            text = "two digits"
        case default
            text = "something else"
        end select
    end function describe

end program conditionals