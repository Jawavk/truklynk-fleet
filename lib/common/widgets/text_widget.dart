import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../pages/Home/presentation/constants/home_theme.dart';

class AppText extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final TextAlign? textAlign;
  final TextStyle? fontStyle;

  const AppText({
    Key? key,
    required this.text,
    required this.fontSize,
    this.fontWeight = FontWeight.normal,
    this.color = HomeTheme.textGrey,
    this.textAlign,
    this.fontStyle
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      overflow: TextOverflow.ellipsis,
      maxLines: 2,
      text,
      textAlign: textAlign,
      style: fontStyle ?? GoogleFonts.poppins(color: color,fontSize: fontSize, fontWeight: fontWeight),
    );
  }
}



class AppTextTwoText extends StatelessWidget {
  final String firstText;
  final String secondText;
  final double fontSize;
  final FontWeight? fontWeight;
  final Color firstColor;
  final Color secondColor;
  final TextAlign? textAlign;
  final FontWeight? firstfontWeight;
  final FontWeight? secondfontWeight;


  const AppTextTwoText({
    Key? key,
    required this.firstText,
    required this.secondText,
    required this.fontSize,
    this.fontWeight,
    required this.firstColor,
    required this.secondColor,
    this.textAlign,
    this.firstfontWeight,
    this.secondfontWeight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return  RichText(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style,
        children: <TextSpan>[
          TextSpan(
            text: firstText,
            style: TextStyle(fontSize: fontSize,fontWeight: firstfontWeight, color: firstColor),
          ),
          TextSpan(
            text: secondText,
            style: TextStyle(fontSize: fontSize,fontWeight: secondfontWeight,color:secondColor),
          ),
        ],
      ),
    );
  }
}


class TitleText extends StatelessWidget {
  final String text;
  final TextAlign? textAlign;
  final int? maxLines;
  final double? size;
  final Color? color;

  const TitleText({
    super.key,
    required this.text,
    this.textAlign = TextAlign.left,
    this.maxLines,
    this.size,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: size ?? 15,
        fontWeight: FontWeight.w600,
        color: color ?? Colors.white,
      ),
      textAlign: textAlign,
      softWrap: true,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class SubtitleText extends StatelessWidget {
  final String text;
  final TextAlign? textAlign;
  final int? maxLines;
  final Color? color;
  final double? size;

  const SubtitleText(
      {super.key,
        required this.text,
        this.textAlign = TextAlign.left,
        this.maxLines,
        this.color,
        this.size});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: size ?? 12,
        fontWeight: FontWeight.w400,
        color: color ?? Colors.grey[400],
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: TextOverflow.clip,
      softWrap: true,
    );
  }
}
