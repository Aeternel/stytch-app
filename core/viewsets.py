from rest_framework.viewsets import ModelViewSet


class BaseModelViewSet(ModelViewSet):
    list_serializer_class = None
    detail_serializer_class = None
    write_serializer_class = None

    def get_serializer_class(self):
        if self.action == "list" and self.list_serializer_class:
            return self.list_serializer_class
        if self.action in {"create", "update", "partial_update"} and self.write_serializer_class:
            return self.write_serializer_class
        if self.detail_serializer_class:
            return self.detail_serializer_class
        return super().get_serializer_class()

