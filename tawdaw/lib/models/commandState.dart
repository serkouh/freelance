import 'dart:convert';

CommandState commandStateFromJson(String str) => CommandState.fromJson(json.decode(str));

String commandStateToJson(CommandState data) => json.encode(data.toJson());

class CommandState {
    int? id;
    String? price;
    DateTime? dateCmd;
    String? buyerId;
    String? paymentModeId;
    String? deliveryModeId;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? commandState;
    String? deliveryState;

    CommandState({
        this.id,
        this.price,
        this.dateCmd,
        this.buyerId,
        this.paymentModeId,
        this.deliveryModeId,
        this.createdAt,
        this.updatedAt,
        this.commandState,
        this.deliveryState,
    });

    factory CommandState.fromJson(Map<String, dynamic> json) => CommandState(
        id: json["id"],
        price: json["price"],
        dateCmd: DateTime.parse(json["date_cmd"]),
        buyerId: json["buyer_id"],
        paymentModeId: json["payment_mode_id"],
        deliveryModeId: json["delivery_mode_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        commandState: json["command_state"],
        deliveryState: json["delivery_state"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "price": price,
        "date_cmd": dateCmd!.toIso8601String(),
        "buyer_id": buyerId,
        "payment_mode_id": paymentModeId,
        "delivery_mode_id": deliveryModeId,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
        "command_state": commandState,
        "delivery_state": deliveryState,
    };
}