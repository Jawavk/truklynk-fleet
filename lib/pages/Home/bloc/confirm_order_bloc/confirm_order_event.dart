part of 'confirm_order_bloc.dart';

abstract class ConfirmOrderEvent {}

class LoadConfirmOrder extends ConfirmOrderEvent {}

class PickOrderEvent extends ConfirmOrderEvent {}
