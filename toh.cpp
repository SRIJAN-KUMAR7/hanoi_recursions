#include <iostream>

class Solution {
public:
    long long toh(int n, int from, int to, int aux) {
        if (n == 1) {
            std::cout << "move disk " << n << " from rod " << from << " to rod " << to << std::endl;
            return 1;
        }

        long long count = toh(n - 1, from, aux, to);
        std::cout << "move disk " << n << " from rod " << from << " to rod " << to << std::endl;
        count++;
        count += toh(n - 1, aux, to, from);

        return count;
    }
};

int main() {
    int n;
    std::cout << "Enter number of disks: ";
    if (!(std::cin >> n) || n <= 0) {
        std::cerr << "Please enter a positive integer for the number of disks." << std::endl;
        return 1;
    }

    Solution solver;
    long long moves = solver.toh(n, 1, 3, 2);
    std::cout << "Total moves: " << moves << std::endl;
    return 0;
}
