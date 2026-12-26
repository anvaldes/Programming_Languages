classdef MyVector
    properties (Access = private)
        data
    end

    methods
        % Constructor: same name as the class
        function obj = MyVector(values)
            obj.data = values(:)';   % always store it as a row vector
        end

        function total = dot(obj, other)
            check_same_size(obj, other);
            total = sum(obj.data .* other.data);
        end

        function n = norm(obj)
            n = sqrt(obj.dot(obj));
        end

        % Value class: returns a modified copy, the original does not change
        function obj = scale(obj, factor)
            obj.data = factor * obj.data;
        end

        % Operator overloading: defines what a + b means
        function c = plus(a, b)
            check_same_size(a, b);
            c = MyVector(a.data + b.data);
        end

        function show(obj, label)
            fprintf('%s%s\n', label, mat2str(obj.data));
        end
    end

    methods (Access = private)
        function check_same_size(a, b)
            if numel(a.data) ~= numel(b.data)
                error('MyVector:size', 'vectors must have the same size');
            end
        end
    end
end