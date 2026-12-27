class Conditionals {

    // if / else if / else
    static String sign(double x) {
        if (x > 0) {
            return "positive";
        } else if (x < 0) {
            return "negative";
        } else {
            return "zero";
        }
    }

    // Modern switch: arrows, several values per case, and it returns a value
    static String dayType(String day) {
        return switch (day) {
            case "Saturday", "Sunday" -> "a weekend day";
            default -> "a weekday";
        };
    }

    public static void main(String[] args) {
        System.out.println(" 3.5 is " + sign(3.5));
        System.out.println("-2.0 is " + sign(-2.0));
        System.out.println(" 0.0 is " + sign(0.0));

        // Logical operators: && (and), || (or), ! (not)
        int n = 12;
        if (n % 2 == 0 && n > 10) {
            System.out.println(n + " is even and greater than 10");
        }

        // Ternary operator: condition ? value_if_true : value_if_false
        String parity = (n % 2 == 0) ? "even" : "odd";
        System.out.println(n + " is " + parity);

        for (String day : new String[] {"Saturday", "Monday"}) {
            System.out.println(day + " is " + dayType(day));
        }

        // Text must be compared with equals, not ==
        String a = "hello";
        String b = new String("hello");
        System.out.println("a == b:      " + (a == b));
        System.out.println("a.equals(b): " + a.equals(b));
    }
}