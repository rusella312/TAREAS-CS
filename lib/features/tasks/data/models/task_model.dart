import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

@freezed
class TaskModel with _$TaskModel {
  @JsonSerializable(explicitToJson: true)
  const factory TaskModel({
    required int id,
    required String title,
    @JsonKey(name: 'body') required String description,
    int? userId,
  }) = _TaskModel;

  const TaskModel._();

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(json);

  Task toEntity() {
    return Task(
      id: id,
      title: title,
      description: description,
    );
  }
}