import java.util.OptionalInt;

class WhileLoop {

    // No while-else: return -1 when the value is not found
    static int findIndex(int[] values, int wanted) {
        int i = 0;
        while (i < values.length) {
            if (values[i] == wanted) {
                return i;
            }
            i++;
        }
        return -1;
    }

    // Modern alternative: OptionalInt says clearly "there may be no result"
    static OptionalInt findOptional(int[] values, int wanted) {
        for (int i = 0; i < values.length; i++) {
            if (values[i] == wanted) {
                return OptionalInt.of(i);
            }
        }
        return OptionalInt.empty();
    }

    public static void main(String[] args) {
        // while: repeat as long as the condition is true
        int n = 3;
        while (n > 0) {
            System.out.print(n + " ");
            n--;
        }
        System.out.println("liftoff!");

        // do-while: the body always runs at least once
        int count = 10;
        do {
            System.out.println("count = " + count);
            count++;
        } while (count < 10);

        int[] values = {4, 8, 15, 16};
        for (int wanted : new int[] {15, 99}) {
            int position = findIndex(values, wanted);
            if (position == -1) {
                System.out.println(wanted + " not found");
            } else {
                System.out.println(wanted + " found at index " + position);
            }
        }

        OptionalInt result = findOptional(values, 99);
        System.out.println("findOptional(99) is present: " + result.isPresent());
    }
}