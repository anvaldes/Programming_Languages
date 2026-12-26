program threads
    use iso_fortran_env, only: dp => real64, int64
    use omp_lib
    implicit none

    integer(int64), parameter :: n = 50000000_int64
    integer :: workers(4) = [1, 2, 4, 8]
    integer :: k, repeat
    real(dp) :: pi_value, best, start

    print '(a, i0, a, i0)', "Fortran, n = ", n, ", threads available: ", omp_get_max_threads()

    do k = 1, size(workers)
        best = huge(1.0_dp)

        ! Repeat and keep the best time to reduce noise
        do repeat = 1, 5
            start = omp_get_wtime()
            pi_value = compute_pi(n, workers(k))
            best = min(best, omp_get_wtime() - start)
        end do

        print '(a, i0, a, f10.8, a, f6.4, a)', "workers: ", workers(k), &
            "  pi: ", pi_value, "  time: ", best, " s"
    end do

contains

    ! Approximates pi by splitting the loop among num_workers threads
    function compute_pi(terms, num_workers) result(pi_value)
        integer(int64), intent(in) :: terms
        integer, intent(in) :: num_workers
        real(dp) :: pi_value, h, x, total
        integer(int64) :: i

        h = 1.0_dp / terms
        total = 0.0_dp

        !$omp parallel do num_threads(num_workers) private(x) reduction(+:total)
        do i = 0, terms - 1
            x = (i + 0.5_dp) * h
            total = total + 4.0_dp / (1.0_dp + x * x)
        end do
        !$omp end parallel do

        pi_value = total * h
    end function compute_pi

end program threads