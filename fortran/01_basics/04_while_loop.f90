program while_loop
    implicit none

    integer :: n, count, k, wanted, position
    integer :: values(4) = [4, 8, 15, 16]
    integer :: wanted_values(2) = [15, 99]

    ! do while: repeat as long as the condition is true
    n = 3
    do while (n > 0)
        write(*, '(i0, a)', advance='no') n, " "
        n = n - 1
    end do
    print '(a)', "liftoff!"

    ! No do-while: an endless do loop that exits at the end
    count = 10
    do
        print '(a, i0)', "count = ", count
        count = count + 1
        if (count >= 10) exit
    end do

    ! No while-else: find_index returns 0 when nothing is found
    do k = 1, size(wanted_values)
        wanted = wanted_values(k)
        position = find_index(values, wanted)
        if (position == 0) then
            print '(i0, a)', wanted, " not found"
        else
            print '(i0, a, i0)', wanted, " found at index ", position
        end if
    end do

    ! Built-in alternative
    print '(a, i0)', "findloc(values, 15) = ", findloc(values, 15, dim=1)

contains

    ! Returns the position of wanted, or 0 if it is not in the array
    function find_index(array, wanted) result(position)
        integer, intent(in) :: array(:)
        integer, intent(in) :: wanted
        integer :: position
        integer :: i

        position = 0
        i = 1
        do while (i <= size(array))
            if (array(i) == wanted) then
                position = i
                exit
            end if
            i = i + 1
        end do
    end function find_index

end program while_loop