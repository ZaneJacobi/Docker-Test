import java.util.Scanner;

public class ioTest {
    public static void main(String[] args) {
        String input = "";
        try (Scanner scan = new Scanner(System.in)) {
            while (!input.equals("q")) {
                input = scan.nextLine();
                System.out.println(input);
            }
        } catch (Exception e) {
            System.out.println(e.getMessage());
        }
        System.out.println("Goodbye!");
        // while (true) {
        //     System.out.println("WASTING RESOURCES YIPPEE!!!!!!!!!!!!!!!!!!!!!!");
        // }
    }
}