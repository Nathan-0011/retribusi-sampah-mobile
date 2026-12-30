/// HOME STATE - State untuk Home/Dashboard

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../features/komplain/data/komplain_model.dart';

class ActivityItem extends Equatable {
  const ActivityItem({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.time,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  final String title;
  final String subtitle;
  final String amount;
  final String time;
  final IconData icon;
  final Color color;
  final Color bgColor;

  @override
  List<Object?> get props =>
      [title, subtitle, amount, time, icon, color, bgColor];
}

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.userName,
    required this.totalTagihan,
    required this.tagihanJatuhTempo,
    required this.totalSudahTerbayar,
    required this.totalPembayaran,
    required this.complaints,
    required this.activities,
  });

  final String userName;
  final int totalTagihan;
  final int tagihanJatuhTempo;
  final int totalSudahTerbayar;
  final double totalPembayaran;
  final List<Komplain> complaints;
  final List<ActivityItem> activities;

  @override
  List<Object?> get props => [
        userName,
        totalTagihan,
        tagihanJatuhTempo,
        totalSudahTerbayar,
        totalPembayaran,
        complaints,
        activities,
      ];
}

class HomeFailure extends HomeState {
  const HomeFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
