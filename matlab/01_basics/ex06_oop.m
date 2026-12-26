function ex06_oop()
    a = MyVector([3, 4]);
    b = MyVector([1, 2]);

    c = a + b;
    c.show('a + b = ');
    fprintf('a . b = %g\n', a.dot(b));
    fprintf('norm of a = %g\n', a.norm());

    scaled = a.scale(2);
    scaled.show('scaled = ');
    a.show('a is still ');

    % Polymorphism: describe calls the right area for each shape
    shapes = {Circle(1), Rectangle(2, 3)};
    for k = 1:numel(shapes)
        shape = shapes{k};
        fprintf('%s\n', shape.describe());
    end

    % Errors can be caught, like try/except in Python
    try
        d = MyVector([1, 2, 3]);
        a + d;
    catch err
        fprintf('Error: %s\n', err.message);
    end
end