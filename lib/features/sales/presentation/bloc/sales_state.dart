import 'package:equatable/equatable.dart';

abstract class SalesState extends Equatable {
  const SalesState();

  @override
  List<Object?> get props => [];
}

class SalesInitial extends SalesState {
  const SalesInitial();

  @override
  List<Object?> get props => [];
}

class SalesLoading extends SalesState {
  const SalesLoading();

  @override
  List<Object?> get props => [];
}

class SalesSuccess extends SalesState {

  const SalesSuccess(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class SalesError extends SalesState {

  const SalesError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
