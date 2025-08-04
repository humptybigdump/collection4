#ifndef _PLANGEN_HPP
#define _PLANGEN_HPP

#include "cnfgen.hpp"

#include <vector>
#include <set>
#include <cmath>
#include <string>

struct DimspecPlanGen {
    CNFGen init;
    CNFGen goal;
    CNFGen uni;
    CNFGen trans;

    bool comments = true;
    void disableComments() {
        comments = false;
        init.disableComments();
        goal.disableComments();
        uni.disableComments();
        trans.disableComments();
    }

    DimspecPlanGen() : init('i'), goal('g'), uni('u'), trans('t') {}

    using Type = int; // number of options

    struct Variable {
        Type type;
        int var; // position in DIMSPEC

        Variable operator!() { return {type, -var}; }
        std::string toString() { return "("+std::to_string((int)type)+","+std::to_string((int)var)+")"; }
    };

    struct Assignment {
        Type type;
        int var;
        int value;
        Assignment() {}
        Assignment(Type t, int var, int val) : type(t), var(var), value(val) {}
        Assignment(Variable v, int val) : type(v.type), var(v.var), value(val) {}
        std::string toString() { return "("+std::to_string((int)type)+","+std::to_string((int)var)+","+std::to_string((int)value)+")"; }
    };

    struct Action {
        std::vector<Assignment> preconds;
        std::vector<Assignment> effects;
    };
    std::vector<Action> actions;

    int actionGroupSize = 0;
    void setActionGroupSize(int size) {
        actionGroupSize = size;
    }

    Variable addObject(Type type) {
        int numbits = init.getNumBitsForOptions(type);

        // do not explicitly remove impossible values as the initial state and actions
        // will disallow them anyway
        // int var = uni.addVariablesExactlyOneBinary(1, type);
        int var = uni.addVariables(numbits);

        init.addVariables(numbits);
        goal.addVariables(numbits);
        trans.addVariables(numbits);

        return {type, var};
    }

    std::vector<Variable> addObjects(int count, Type type) {
        std::vector<Variable> vars;

        for(int i = 0; i < count; i++)
            vars.push_back(addObject(type));

        return vars;
    }

    #ifdef CNF_HAS_RANGES
    template<std::ranges::range P, std::ranges::range E>
    void addAction(P preconditions, E effects)
    #else
    template<typename P, typename E>
    void addAction(std::vector<P> preconditions, std::vector<E> effects)
    #endif
    {
        actions.push_back(Action());
        auto& precond = actions.back().preconds;
        auto& eff     = actions.back().effects;

        precond.insert(precond.end(),
            CNF_BEGIN(preconditions),
            CNF_END(preconditions));

        eff.insert(eff.end(),
            CNF_BEGIN(effects),
            CNF_END(effects));
    }

    void addInitial(Variable var, int value) {
        int numbits = init.getNumBitsForOptions(var.type);

        if(comments)
            init.out << "c (plangen) add initial clause: var " << var.var << " has value " << value << "\n";
        
        for(int i = 0; i < numbits; i++) {
            int bitvar = var.var + i;
            if(!(value & (1<<i)))
                bitvar = -bitvar;
            init.printClause(bitvar);
        }
    }

    void addGoal(Variable var, int value) {
        int numbits = init.getNumBitsForOptions(var.type);

        if(comments)
            goal.out << "c (plangen) add goal clause: var " << var.var << " has value " << value << "\n";

        for(int i = 0; i < numbits; i++) {
            int bitvar = var.var + i;
            if(!(value & (1<<i)))
                bitvar = -bitvar;
            goal.printClause(bitvar);
        }
    }

    int tryEstimateGroupSize(int n) {
        int root = static_cast<int>(std::ceil(std::sqrt(n)));

        int bestFactor = 1;
        std::vector<int> factors;

        int left = n;
        bool factorFound = true;
        while (factorFound) {
            factorFound = false;
            const std::vector<int> primes { 2, 3, 5, 7, 13, 17, 19, 23, 29, 31,	37,	41,	43,	47,	53,	59,	61,	67,	71, 73,	79,	83,	89,	97 };
            for(int p : primes) {
                if (left % p == 0) {
                    factors.push_back(p);
                    left /= p;
                    factorFound = true;
                    break;
                }
            }
        }

        for(unsigned long i = 0; i < (static_cast<unsigned long>(1)<<factors.size()); i++) {
            int groupSize = 1; 
            for(int j = 0; j < factors.size(); j++)
                if(i & (1<<j)) groupSize *= factors[j];
            
            if(groupSize < root && groupSize > bestFactor)
                bestFactor = groupSize;
        }
        return bestFactor;
    }

    void writeDimspecToStdOut() {

        // finalize actions

        int nonActionVariablesCount = trans.varCount;

        int actionVars;
        int oldVarCount = uni.varCount;

        if(comments)
            uni.out << "c (plangen) add " << actions.size() << " actions as variables\n";

        if(actionGroupSize == 0) {
            int estimate = tryEstimateGroupSize(actions.size());
            if(estimate == 1)
                actionVars = uni.addVariablesExactlyOneNaive(1, actions.size());
            else
                actionVars = uni.addVariablesExactlyOneCommander(1, actions.size(), estimate);
        }
        else
            actionVars = uni.addVariablesExactlyOneCommander(1, actions.size(), actionGroupSize);

        int newVarCount = uni.varCount - oldVarCount;
        if(comments) {
            trans.out << "c (plangen) add action variables\n";
            init.out << "c (plangen) add action variables\n";
            goal.out << "c (plangen) add action variables\n";
        }
        trans.addVariables(newVarCount);
        init.addVariables(newVarCount);
        goal.addVariables(newVarCount);
        
        // double amount of variables in trans for next step
        int allVariablesCount = trans.varCount;
        if(comments) trans.out << "c num vars: " << init.varCount << "," << goal.varCount << ","
            << uni.varCount << "," << trans.varCount << "\n";
        if(comments) trans.out << "c (plangen) double variables for next timestep\n";
        trans.addVariables(allVariablesCount - 1);

        if(comments) uni.out << "c add action preconditions\n";
        if(comments) trans.out << "c add actions effects\n";

        // create support list for all non action variables. each entry is an action variable
        std::vector<std::set<int>> supportnotpre(nonActionVariablesCount + 1);
        std::vector<std::set<int>> supporteff(nonActionVariablesCount + 1);

        std::vector<std::set<int>> supportpre(nonActionVariablesCount + 1);
        std::vector<std::set<int>> supportnoteff(nonActionVariablesCount + 1);

        for(unsigned int a = 0; a < actions.size(); a++) {
            auto& action = actions[a];
            int actionVar = actionVars + a;

            // preconditions
            for(auto var : action.preconds) {
                int numbits = CNFGen::getNumBitsForOptions(var.type);

                if(comments)
                    uni.out << "c add precondition for action " << actionVar << ": var"
                        << var.var << " = " << var.value << "\n";

                for(int i = 0; i < numbits; i++) {
                    int bitvar = var.var + i;
                    if(!(var.value & (1<<i)))
                        bitvar = -bitvar;
                    uni.printClause(-actionVar, bitvar);

                    if(!(var.value & (1<<i)))
                        supportnotpre.at(std::abs(bitvar)).insert(actionVar);
                    else
                        supportpre.at(std::abs(bitvar)).insert(actionVar);
                }
            }

            // effects
            for(auto var : action.effects) {
                int numbits = CNFGen::getNumBitsForOptions(var.type);

                if(comments)
                    trans.out << "c add effect for action " << actionVar << ": var"
                        << var.var << " = " << var.value << "\n";

                for(int i = 0; i < numbits; i++) {
                    int bitvar = var.var + i;
                    int clausevar = bitvar + allVariablesCount - 1; // shift to next timestep

                    // optimization: if a value for this variable is contained in preconditions,
                    // bits that do not change do not have to be included as an action
                    bool hasBitChanged = true;
                    for(auto& p : action.preconds)
                        if(p.var == var.var)
                            if((var.value & (1<<i)) == (p.value & (1<<i)))
                                hasBitChanged = false;

                    if(!(var.value & (1<<i)))
                        clausevar = -clausevar;

                    if(hasBitChanged)
                        trans.printClause(-actionVar, clausevar);
                    // else trans.out << "c removed: -" << actionVar << ", " << clausevar << std::endl;

                    if(var.value & (1<<i))
                        supporteff.at(bitvar).insert(actionVar);
                    else
                        supportnoteff.at(std::abs(bitvar)).insert(actionVar);
                }
            }
        }

        if(comments)
            trans.out << "c add actions support constraint (!var_t & var_t+1 -> a1 | a2 |... )\n";

        for(unsigned int i = 1; i < supportnotpre.size() - 1; i++) {
            if(comments) {
                trans.out << "c supportNotPre: ";
                for(auto e : supportnotpre[i])
                    trans.out << e << " ";
                trans.out << "\nc supportEff: ";
                for(auto e : supporteff[i])
                    trans.out << e << " ";
                trans.out << "\n";
            }


            int var = i;
            int varNextTimestep = var + allVariablesCount - 1;

            std::vector<int> onClause;
            std::vector<int> offClause;
            onClause.push_back(var);
            onClause.push_back(-varNextTimestep);
            offClause.push_back(-var);
            offClause.push_back(varNextTimestep);
            
            #ifdef CNF_HAS_RANGES
            auto actionsOn = supportnotpre.at(i)
                | std::views::filter([&](int a) { return supporteff.at(i).contains(a); });
            auto actionsOff = supportpre.at(i)
                | std::views::filter([&](int a) { return supportnoteff.at(i).contains(a); });
            #else
            std::vector<int> actionsOn;
            std::vector<int> actionsOff;
            for(auto e : supportnotpre.at(i))
                if(supporteff.at(i).find(e) != supporteff.at(i).end())
                    actionsOn.push_back(e);
            for(auto e : supportpre.at(i))
                if(supportnoteff.at(i).find(e) != supportnoteff.at(i).end())
                    actionsOff.push_back(e);
            #endif

            onClause.insert(onClause.end(),
                CNF_BEGIN(actionsOn),
                CNF_END(actionsOn));
            offClause.insert(offClause.end(),
                CNF_BEGIN(actionsOff),
                CNF_END(actionsOff));

            trans.printClause(onClause);
            trans.printClause(offClause);
        }


        // write dimspec file

        init.writeToStdCout();
        uni.writeToStdCout();
        goal.writeToStdCout();
        trans.writeToStdCout();
    }
};

#endif
