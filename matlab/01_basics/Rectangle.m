classdef Rectangle < Shape
    properties
        width
        height
    end

    methods
        function obj = Rectangle(width, height)
            obj.width = width;
            obj.height = height;
        end

        function a = area(obj)
            a = obj.width * obj.height;
        end
    end
end