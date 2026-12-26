module matrix_module
    use iso_fortran_env, only: dp => real64
    implicit none

contains

    ! Row by row: each y(i) is the dot product of row i and x
    function multiply_by_rows(A, x) result(y)
        real(dp), intent(in) :: A(:, :), x(:)
        real(dp) :: y(size(A, 1))
        integer :: i, j
        y = 0.0_dp
        do i = 1, size(A, 1)
            do j = 1, size(A, 2)
                y(i) = y(i) + A(i, j) * x(j)
            end do
        end do
    end function multiply_by_rows

    ! Column by column: follows the order in which Fortran stores A
    function multiply_by_columns(A, x) result(y)
        real(dp), intent(in) :: A(:, :), x(:)
        real(dp) :: y(size(A, 1))
        integer :: i, j
        y = 0.0_dp
        do j = 1, size(A, 2)
            do i = 1, size(A, 1)
                y(i) = y(i) + A(i, j) * x(j)
            end do
        end do
    end function multiply_by_columns

end module matrix_module

program matrix_vector
    use iso_fortran_env, only: dp => real64, int64
    use matrix_module
    implicit none

    integer, parameter :: n = 4000
    real(dp) :: A(2, 3), x(3)
    real(dp), allocatable :: B(:, :), z(:), y(:)
    real(dp) :: start, time_rows, time_columns, time_matmul
    integer :: k

    ! reshape fills by columns; order=[2, 1] fills by rows instead
    A = reshape([1.0_dp, 2.0_dp, 3.0_dp, 4.0_dp, 5.0_dp, 6.0_dp], [2, 3], order=[2, 1])
    x = [1.0_dp, 2.0_dp, 3.0_dp]

    print '(a, *(f0.1, 1x))', "by rows:    ", multiply_by_rows(A, x)
    print '(a, *(f0.1, 1x))', "by columns: ", multiply_by_columns(A, x)
    print '(a, *(f0.1, 1x))', "matmul:     ", matmul(A, x)

    ! Same operations, different memory access order
    allocate(B(n, n), z(n))
    call random_number(B)
    call random_number(z)

    time_rows = huge(1.0_dp)
    time_columns = huge(1.0_dp)
    time_matmul = huge(1.0_dp)
    do k = 1, 5
        start = wall_time()
        y = multiply_by_rows(B, z)
        time_rows = min(time_rows, wall_time() - start)

        start = wall_time()
        y = multiply_by_columns(B, z)
        time_columns = min(time_columns, wall_time() - start)

        start = wall_time()
        y = matmul(B, z)
        time_matmul = min(time_matmul, wall_time() - start)
    end do

    print '(/, a, i0)', "n = ", n
    print '(a, f0.2, a)', "by rows:    ", time_rows * 1000, " ms"
    print '(a, f0.2, a)', "by columns: ", time_columns * 1000, " ms"
    print '(a, f0.2, a)', "matmul:     ", time_matmul * 1000, " ms"
    print '(a, f0.4)', "check: ", sum(y) / n

contains

    ! Current time in seconds
    function wall_time() result(t)
        integer(int64) :: count, rate
        real(dp) :: t
        call system_clock(count, rate)
        t = real(count, dp) / real(rate, dp)
    end function wall_time

end program matrix_vector