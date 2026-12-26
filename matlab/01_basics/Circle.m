classdef Circle < Shape
    properties
        radius
    end

    methods
        function obj = Circle(radius)
            obj.radius = radius;
        end

        function a = area(obj)
            a = pi * obj.radius^2;
        end
    end
end