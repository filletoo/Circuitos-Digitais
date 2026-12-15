def converter_bin(num, quant_bits):
    return f"{num:0{quant_bits}b}"

def montar_TV(sequencia):
    cabecalho = "Q3 Q2 Q1 Q0 C2 C1 C0 | J3 K3 J2 K2 J1 K1 J0 K0 C_J2 C_K2 C_J1 C_K1 C_J0 C_K0\n"
    cabecalho += "~"*55 + '\n'

    cont = 7

    tabela = {}
    for i in range(2**7):
        bin = converter_bin(i, 7)
        tabela[bin] = []
        for _ in range(7):
            tabela[bin].append(["X", "X"])

    bin1 = '0000'
    bin_cont1 = '000'

    bin2 = converter_bin(sequencia[0], 4)
    bin_cont2 = converter_bin(7, 3)

    bin1_str = bin1 + bin_cont1

    for i in range(4):
        if bin1[i] == '0' and bin2[i] == '0':
            tabela[bin1_str][i][0] = 0
            tabela[bin1_str][i][1] = 'X'

        elif bin1[i] == '0' and bin2[i] == '1':
            tabela[bin1_str][i][0] = 1
            tabela[bin1_str][i][1] = 'X'

        elif bin1[i] == '1' and bin2[i] == '0':
            tabela[bin1_str][i][0] = 'X'
            tabela[bin1_str][i][1] = 1 

        elif bin1[i] == '1' and bin2[i] == '1':
            tabela[bin1_str][i][0] = 'X'
            tabela[bin1_str][i][1] = 0

    for i in range(3):
        if bin_cont1[i] == '0' and bin_cont2[i] == '0':
            tabela[bin1_str][i + 4][0] = 0
            tabela[bin1_str][i + 4][1] = 'X'

        elif bin_cont1[i] == '0' and bin_cont2[i] == '1':
            tabela[bin1_str][i + 4][0] = 1
            tabela[bin1_str][i + 4][1] = 'X'

        elif bin_cont1[i] == '1' and bin_cont2[i] == '0':
            tabela[bin1_str][i + 4][0] = 'X'
            tabela[bin1_str][i + 4][1] = 1 

        elif bin_cont1[i] == '1' and bin_cont2[i] == '1':
            tabela[bin1_str][i + 4][0] = 'X'
            tabela[bin1_str][i + 4][1] = 0

    with open(f"seq{"_".join(list(map(str, sequencia)))}.txt", "w") as f:
        f.write(cabecalho)

        for n in range(len(sequencia)):
            bin1 = converter_bin(sequencia[n], 4)
            bin_cont1 = converter_bin(cont, 3)

            if n == len(sequencia) - 1:
                bin2 = converter_bin(sequencia[0], 4)
                bin_cont2 = converter_bin(7, 3)
            else:
                bin2 = converter_bin(sequencia[n + 1], 4)
                bin_cont2 = converter_bin(cont - 1, 3)

            bin1_str = bin1 + bin_cont1

            for i in range(4):
                if bin1[i] == '0' and bin2[i] == '0':
                    tabela[bin1_str][i][0] = 0
                    tabela[bin1_str][i][1] = 'X'

                elif bin1[i] == '0' and bin2[i] == '1':
                    tabela[bin1_str][i][0] = 1
                    tabela[bin1_str][i][1] = 'X'

                elif bin1[i] == '1' and bin2[i] == '0':
                    tabela[bin1_str][i][0] = 'X'
                    tabela[bin1_str][i][1] = 1 

                elif bin1[i] == '1' and bin2[i] == '1':
                    tabela[bin1_str][i][0] = 'X'
                    tabela[bin1_str][i][1] = 0

            for i in range(3):
                if bin_cont1[i] == '0' and bin_cont2[i] == '0':
                    tabela[bin1_str][i + 4][0] = 0
                    tabela[bin1_str][i + 4][1] = 'X'

                elif bin_cont1[i] == '0' and bin_cont2[i] == '1':
                    tabela[bin1_str][i + 4][0] = 1
                    tabela[bin1_str][i + 4][1] = 'X'

                elif bin_cont1[i] == '1' and bin_cont2[i] == '0':
                    tabela[bin1_str][i + 4][0] = 'X'
                    tabela[bin1_str][i + 4][1] = 1 

                elif bin_cont1[i] == '1' and bin_cont2[i] == '1':
                    tabela[bin1_str][i + 4][0] = 'X'
                    tabela[bin1_str][i + 4][1] = 0

            cont -= 1

        for key in tabela:
            outro = key + "|"
            item = tabela[key]
            
            for i in range(7):
                for j in range(2):
                    outro += str(item[i][j])
            
            f.write(" ".join(outro))
            f.write("\n")
            
    return tabela

print("Digite 'x' para parar o programa\n")

while True:
    entrada = input("Digite o inicio e o fim da sequencia:\n").strip()
    if entrada.lower() == "x": break

    entrada = list(map(int, entrada.split()))
    montar_TV(entrada)
    print("Tabela montada\n")

