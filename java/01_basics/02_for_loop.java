class ForLoop {
    public static void main(String[] args) {
        // Classic for: start; condition; step (same as C and C++)
        System.out.print("Counting: ");
        for (int i = 0; i < 5; i++) {
            System.out.print(i + " ");
        }
        System.out.println();

        // Custom step: count down by 2
        System.out.print("Countdown: ");
        for (int i = 10; i > 0; i -= 2) {
            System.out.print(i + " ");
        }
        System.out.println();

        // Arrays have a fixed size, but they know their length
        double[] values = {1.5, 2.5, 3.0};
        double total = 0.0;
        for (int i = 0; i < values.length; i++) {
            total += values[i];
        }
        System.out.println("Total: " + total);

        // Enhanced for: visit each element directly
        for (double value : values) {
            System.out.println("value = " + value);
        }

        // Streams: a functional style, like Scala
        double sum = java.util.Arrays.stream(values).sum();
        System.out.println("Total with streams: " + sum);
    }
}