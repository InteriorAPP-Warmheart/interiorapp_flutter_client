/// 쇼룸에 글이나 댓글을 남긴 사람. 프로필 화면이 이 값으로 열린다.
///
/// 지금 서버는 글과 댓글에 작성자 이름과 사진만 보내서 이름으로 사람을
/// 가린다. 사용자 아이디가 오면 그 값으로 바꾼다.
class ShowroomMember {
  const ShowroomMember({required this.name, this.photoUrl = ''});

  final String name;
  final String photoUrl;
}
