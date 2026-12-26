classdef Shape
    methods
        % Each subclass must replace this method with its own
        function a = area(obj)
            error('Shape:area', 'area must be defined by each subclass');
        end

        % Shared by all subclasses: class(obj) gives the real class name
        function text = describe(obj)
            text = sprintf('%s area: %.2f', class(obj), obj.area());
        end
    end
end