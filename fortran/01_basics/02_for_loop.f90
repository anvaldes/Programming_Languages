program for_loop
    use iso_fortran_env, only: dp => real64
    implicit none

    ! All declarations go at the top, before any instruction
    integer :: i
    real(dp) :: values(3) = [1.5_dp, 2.5_dp, 3.0_dp]
    real(dp) :: total

    ! do loop: both ends are included, so 0, 1, 2, 3, 4
    write(*, '(a)', advance='no') "Counting: "
    do i = 0, 4
        write(*, '(i0, a)', advance='no') i, " "
    end do
    print *

    ! The third number is the step
    write(*, '(a)', advance='no') "Countdown: "
    do i = 10, 1, -2
        write(*, '(i0, a)', advance='no') i, " "
    end do
    print *

    ! Visit each element: indices start at 1
    total = 0.0_dp
    do i = 1, size(values)
        total = total + values(i)
    end do
    print '(a, f0.1)', "Total: ", total

    ! Built-in function: no loop needed
    print '(a, f0.1)', "Total with sum: ", sum(values)

    do i = 1, size(values)
        print '(a, i0, a, f0.1)', "values(", i, ") = ", values(i)
    end do

    ! Implied do loop: generates a list inside a single line
    print '(a, *(i0, 1x))', "Squares: ", (i * i, i = 1, 4)
end program for_loop