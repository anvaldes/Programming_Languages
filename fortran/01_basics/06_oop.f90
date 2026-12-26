module vector_module
    use iso_fortran_env, only: dp => real64
    implicit none
    private
    public :: my_vector, new_vector, shape, circle, rectangle, shape_holder

    real(dp), parameter :: pi = acos(-1.0_dp)

    ! A derived type: data plus the procedures bound to it
    type :: my_vector
        private
        real(dp), allocatable :: data(:)
    contains
        procedure :: dot => vector_dot
        procedure :: norm => vector_norm
        procedure :: scale_by => vector_scale
        procedure :: same_size => vector_same_size
        procedure :: show => vector_show
        procedure, private :: vector_add
        generic :: operator(+) => vector_add
    end type my_vector

    ! Abstract type: declares area, but each child must define it
    type, abstract :: shape
    contains
        procedure(area_interface), deferred :: area
    end type shape

    abstract interface
        function area_interface(self) result(a)
            import :: shape, dp
            class(shape), intent(in) :: self
            real(dp) :: a
        end function area_interface
    end interface

    ! extends: circle and rectangle inherit from shape
    type, extends(shape) :: circle
        real(dp) :: radius
    contains
        procedure :: area => circle_area
    end type circle

    type, extends(shape) :: rectangle
        real(dp) :: width, height
    contains
        procedure :: area => rectangle_area
    end type rectangle

    ! Arrays cannot mix types directly, so each element holds one shape
    type :: shape_holder
        class(shape), allocatable :: item
    end type shape_holder

contains

    ! "Constructor": needed because data is private
    function new_vector(values) result(v)
        real(dp), intent(in) :: values(:)
        type(my_vector) :: v
        v%data = values
    end function new_vector

    function vector_same_size(self, other) result(ok)
        class(my_vector), intent(in) :: self, other
        logical :: ok
        ok = size(self%data) == size(other%data)
    end function vector_same_size

    function vector_dot(self, other) result(total)
        class(my_vector), intent(in) :: self, other
        real(dp) :: total
        total = dot_product(self%data, other%data)
    end function vector_dot

    function vector_norm(self) result(n)
        class(my_vector), intent(in) :: self
        real(dp) :: n
        n = sqrt(self%dot(self))
    end function vector_norm

    subroutine vector_scale(self, factor)
        class(my_vector), intent(inout) :: self
        real(dp), intent(in) :: factor
        self%data = factor * self%data
    end subroutine vector_scale

    ! Defines what a + b means
    function vector_add(self, other) result(c)
        class(my_vector), intent(in) :: self, other
        type(my_vector) :: c
        c%data = self%data + other%data
    end function vector_add

    subroutine vector_show(self, label)
        class(my_vector), intent(in) :: self
        character(len=*), intent(in) :: label
        write(*, '(a, "[ ")', advance='no') label
        write(*, '(*(f0.1, 1x))', advance='no') self%data
        write(*, '(a)') "]"
    end subroutine vector_show

    function circle_area(self) result(a)
        class(circle), intent(in) :: self
        real(dp) :: a
        a = pi * self%radius**2
    end function circle_area

    function rectangle_area(self) result(a)
        class(rectangle), intent(in) :: self
        real(dp) :: a
        a = self%width * self%height
    end function rectangle_area

end module vector_module

program oop
    use iso_fortran_env, only: dp => real64
    use vector_module
    implicit none

    type(my_vector) :: a, b, c, d
    type(shape_holder) :: shapes(2)
    integer :: k

    a = new_vector([3.0_dp, 4.0_dp])
    b = new_vector([1.0_dp, 2.0_dp])

    c = a + b
    call c%show("a + b = ")
    print '(a, f0.1)', "a . b = ", a%dot(b)
    print '(a, f0.1)', "norm of a = ", a%norm()

    call a%scale_by(2.0_dp)
    call a%show("a after scale = ")

    ! Polymorphism: area() calls the right version for each shape
    allocate(shapes(1)%item, source=circle(1.0_dp))
    allocate(shapes(2)%item, source=rectangle(2.0_dp, 3.0_dp))
    do k = 1, size(shapes)
        select type (s => shapes(k)%item)
        type is (circle)
            write(*, '(a)', advance='no') "Circle"
        type is (rectangle)
            write(*, '(a)', advance='no') "Rectangle"
        end select
        print '(a, f0.2)', " area: ", shapes(k)%item%area()
    end do

    ! No exceptions: check the condition before operating
    d = new_vector([1.0_dp, 2.0_dp, 3.0_dp])
    if (.not. a%same_size(d)) then
        print '(a)', "Error: vectors must have the same size"
    end if
end program oop