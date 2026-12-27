// Every Java program lives inside a class
class Sum {

    // Overloading: same name, a different version for each type
    static int add(int a, int b) {
        return a + b;
    }

    static double add(double a, double b) {
        return a + b;
    }

    // Generic version: accepts any kind of Number
    static <T extends Number> double addNumbers(T a, T b) {
        return a.doubleValue() + b.doubleValue();
    }

    // Entry point of the program
    public static void main(String[] args) {
        System.out.println("add(2, 3)          = " + add(2, 3));
        System.out.println("add(1.5, 2.2)      = " + add(1.5, 2.2));
        System.out.println("add(2, 3.5)        = " + add(2, 3.5));
        System.out.println("addNumbers(2, 3.5) = " + addNumbers(2, 3.5));
    }
}