module solver_module
    use iso_fortran_env, only: dp => real64
    implicit none

    ! LAPACK's dgesv: solves A x = b with LU factorization and partial pivoting
    interface
        subroutine dgesv(n, nrhs, a, lda, ipiv, b, ldb, info)
            import :: dp
            integer, intent(in) :: n, nrhs, lda, ldb
            real(dp), intent(inout) :: a(lda, *), b(ldb, *)
            integer, intent(out) :: ipiv(*), info
        end subroutine dgesv
    end interface

contains

    ! H(i, j) = 1 / (i + j - 1), because indices start at 1
    function hilbert(n) result(H)
        integer, intent(in) :: n
        real(dp) :: H(n, n)
        integer :: i, j
        do j = 1, n
            do i = 1, n
                H(i, j) = 1.0_dp / (i + j - 1)
            end do
        end do
    end function hilbert

    ! Gaussian elimination with partial pivoting, working by columns.
    ! A and b are overwritten; the solution is left in b.
    subroutine solve(A, b, info)
        real(dp), intent(inout) :: A(:, :), b(:)
        integer, intent(out) :: info
        integer :: n, k, j, pivot

        n = size(A, 1)
        info = 0

        ! Step 1: make A upper triangular
        do k = 1, n
            ! Position of the largest |A(i, k)| for i >= k
            pivot = k - 1 + maxloc(abs(A(k:n, k)), dim=1)
            if (A(pivot, k) == 0.0_dp) then
                info = k
                return
            end if

            ! Swap rows k and pivot in one line each
            if (pivot /= k) then
                A([k, pivot], k:n) = A([pivot, k], k:n)
                b([k, pivot]) = b([pivot, k])
            end if

            ! Store the factors in column k and update b
            A(k+1:n, k) = A(k+1:n, k) / A(k, k)
            b(k+1:n) = b(k+1:n) - A(k+1:n, k) * b(k)

            ! Update the remaining columns
            do j = k + 1, n
                A(k+1:n, j) = A(k+1:n, j) - A(k+1:n, k) * A(k, j)
            end do
        end do

        ! Step 2: back substitution, from the last column to the first
        do j = n, 1, -1
            b(j) = b(j) / A(j, j)
            b(1:j-1) = b(1:j-1) - A(1:j-1, j) * b(j)
        end do
    end subroutine solve

end module solver_module

program hilbert_benchmark
    use iso_fortran_env, only: dp => real64, int64
    use solver_module
    implicit none

    integer, parameter :: max_n = 100
    real(dp), allocatable :: H(:, :), work_A(:, :), b(:), work_b(:), x_true(:)
    integer, allocatable :: ipiv(:)
    integer :: n, block, r, info, own_unit, lapack_unit
    real(dp) :: start, best_own, best_lapack, error_own, error_lapack

    open(newunit=own_unit, file="fortran/03_linear_system/results/fortran.txt", status="replace")
    open(newunit=lapack_unit, file="fortran/03_linear_system/results/lapack.txt", status="replace")
    write(own_unit, '(a)') "Fortran (Gaussian elimination)"
    write(own_unit, '(a)') " n   relative error   time (us)"
    write(lapack_unit, '(a)') "Fortran (LAPACK dgesv)"
    write(lapack_unit, '(a)') " n   relative error   time (us)"

    print '(a)', " n   own error    own (us)   LAPACK error  LAPACK (us)"

    do n = 1, max_n
        H = hilbert(n)
        x_true = [(1.0_dp, r = 1, n)]
        b = matmul(H, x_true)
        if (allocated(ipiv)) deallocate(ipiv)
        allocate(ipiv(n))

        ! Our solver: best of 20 blocks, fresh copies for every solve
        best_own = huge(1.0_dp)
        do block = 1, 20
            start = wall_time()
            do r = 1, 100
                work_A = H
                work_b = b
                call solve(work_A, work_b, info)
            end do
            best_own = min(best_own, (wall_time() - start) / 100 * 1.0e6_dp)
        end do
        if (info /= 0) error stop "matrix is singular"
        error_own = norm2(work_b - x_true) / norm2(x_true)

        ! LAPACK: same measurement
        best_lapack = huge(1.0_dp)
        do block = 1, 20
            start = wall_time()
            do r = 1, 100
                work_A = H
                work_b = b
                call dgesv(n, 1, work_A, n, ipiv, work_b, n, info)
            end do
            best_lapack = min(best_lapack, (wall_time() - start) / 100 * 1.0e6_dp)
        end do
        if (info /= 0) error stop "matrix is singular"
        error_lapack = norm2(work_b - x_true) / norm2(x_true)

        write(own_unit, '(i3, es17.2, f12.3)') n, error_own, best_own
        write(lapack_unit, '(i3, es17.2, f12.3)') n, error_lapack, best_lapack
        print '(i3, es13.2, f12.3, es15.2, f13.3)', n, error_own, best_own, error_lapack, best_lapack
    end do

    close(own_unit)
    close(lapack_unit)

contains

    function wall_time() result(t)
        integer(int64) :: count, rate
        real(dp) :: t
        call system_clock(count, rate)
        t = real(count, dp) / real(rate, dp)
    end function wall_time

end program hilbert_benchmark