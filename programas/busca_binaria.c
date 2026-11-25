#include <stdio.h>

int binary_search(int vetor[16], int l, int r, int val);

int main()
{
  int vetor[16] = {8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23};

  int res = binary_search(vetor, 0, 15, 23);
  if (res > -1)
  {
    printf("valor encontrado no indice %d\n", res);
  }
  else
  {
    printf("não foi possivel encontrar o valor procurado");
  }
  return 0;
}

int binary_search(int vetor[16], int l, int r, int val)
{
  if (l > r)
  {
    return -1;
  }
  int m = l + (r - l) / 2;
  if (vetor[m] == val)
  {
    return m;
  }
  if (val < vetor[m])
  {
    return binary_search(vetor, l, m - 1, val);
  }
  return binary_search(vetor, m + 1, r, val);
}