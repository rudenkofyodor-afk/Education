#include <iostream>

int main() {
    double a;
    double b;
    char op;

    std::cout << "Введите два числа: ";
    if (!(std::cin >> a >> b)) {
        std::cerr << "Ошибка: введите два числа.\n";
        return 1;
    }

    std::cout << "Введите операцию (+, -, *, /): ";
    if (!(std::cin >> op)) {
        std::cerr << "Ошибка: не удалось прочитать операцию.\n";
        return 1;
    }

    switch (op) {
        case '+':
            std::cout << a + b << '\n';
            break;
        case '-':
            std::cout << a - b << '\n';
            break;
        case '*':
            std::cout << a * b << '\n';
            break;
        case '/':
            if (b == 0) {
                std::cerr << "Ошибка: деление на ноль.\n";
                return 1;
            }
            std::cout << a / b << '\n';
            break;
        default:
            std::cerr << "Ошибка: неизвестная операция.\n";
            return 1;
    }

    return 0;
}
