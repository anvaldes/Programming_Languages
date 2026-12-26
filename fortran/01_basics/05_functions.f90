module functions_module
    use iso_fortran_env, only: dp => real64
    implicit none

contains

    ! elemental: works on a single number and on whole arrays
    elemental function square(x) result(y)
        real(dp), intent(in) :: x
        real(dp) :: y
        y = x * x
    end function square

    function mean(values) result(average)
        real(dp), intent(in) :: values(:)
        real(dp) :: average
        if (size(values) == 0) then
            average = 0.0_dp
        else
            average = sum(values) / size(values)
        end if
    end function mean

    ! value: the subroutine gets its own copy of x
    subroutine double_copy(x)
        real(dp), value :: x
        x = 2.0_dp * x
        print '(a, f0.1)', "inside double_copy: ", x
    end subroutine double_copy

    ! intent(inout): reads x and writes back to the original
    subroutine double_in_place(x)
        real(dp), intent(inout) :: x
        x = 2.0_dp * x
    end subroutine double_in_place

    ! intent(out): the subroutine only writes these arguments
    subroutine min_max(values, lowest, highest)
        real(dp), intent(in) :: values(:)
        real(dp), intent(out) :: lowest, highest
        lowest = minval(values)
        highest = maxval(values)
    end subroutine min_max

    ! optional: the caller may leave factor out
    function scaled(x, factor) result(y)
        real(dp), intent(in) :: x
        real(dp), intent(in), optional :: factor
        real(dp) :: y
        if (present(factor)) then
            y = factor * x
        else
            y = 10.0_dp * x
        end if
    end function scaled

end module functions_module

program functions
    use functions_module
    implicit none

    real(dp) :: a, lowest, highest
    real(dp) :: values(3) = [1.0_dp, 2.0_dp, 6.0_dp]

    print '(a, f0.1)', "square(3) = ", square(3.0_dp)
    print '(a, *(f0.1, 1x))', "square([1, 2, 3]) = ", square([1.0_dp, 2.0_dp, 3.0_dp])

    a = 5.0_dp
    call double_copy(a)
    print '(a, f0.1)', "after double_copy: ", a
    call double_in_place(a)
    print '(a, f0.1)', "after double_in_place: ", a

    print '(a, f0.1)', "mean = ", mean(values)
    call min_max(values, lowest, highest)
    print '(a, f0.1, a, f0.1)', "lowest: ", lowest, ", highest: ", highest

    print '(a, f0.1)', "scaled(2) = ", scaled(2.0_dp)
    print '(a, f0.1)', "scaled(2, 3) = ", scaled(2.0_dp, 3.0_dp)
    print '(a, f0.1)', "scaled(2, factor = 3) = ", scaled(2.0_dp, factor=3.0_dp)
end program functions